import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as p;

import '../core_crypto/block_crypto.dart';
import '../core_crypto/crypto_worker.dart';
import '../core_crypto/hmac_sha256.dart';
import '../core_models/models.dart';
import '../core_transfer/streaming_upload.dart';
import '../core_transfer/transfer.dart';
import '../db/database.dart';
import '../streaming_server/block_source.dart';
import '../streaming_server/stream_server.dart';
import '../telegram_gateway/gateway.dart';
import '../telegram_gateway/local_gateway.dart';
import 'metadata_sync.dart';
import 'parity.dart';
import 'parity_collector.dart';
import 'resilient_channel.dart';
import 'secret_store.dart';
import 'thumbnail_cache.dart';
import 'thumbnail_generator.dart';
import 'thumbnail_pipeline.dart';

export 'thumbnail_generator.dart' show maxThumbnailSourceBytes;
export 'thumbnail_pipeline.dart' show ThumbnailLoadHandle;

/// One file version is grouped into parts of 128 blocks of 256 KiB (32 MiB
/// plaintext per part). Legacy vaults used 16 blocks (4 MiB per part).
const int importBlockSize = 256 * 1024;
const int importPartBlockCount = 128;
const int legacyImportPartBlockCount = 16;

/// The demo imports the whole file into memory, so it caps the size.
const int maxImportBytes = 32 * 1024 * 1024;

/// Upper bound on total plaintext packed into one bundle (36 MiB so 32 MiB
/// bundles always fit without bumping into the single-file demo limit).
const int maxBundleImportBytes = 36 * 1024 * 1024;

/// Sentinel chat id and remote id prefix for Stage-1 local encrypted files.
const String pendingUploadChatId = 'pending_upload';

/// Whether [parts] are still only staged on this device.
bool isPendingUploadParts(List<PartRef> parts) =>
    parts.length == 1 &&
    parts.single.chatId == pendingUploadChatId &&
    parts.single.remoteFileId.startsWith(localStagedRemotePrefix);

/// The vault as a snapshot describes it, leaving out files whose upload has
/// not finished. Read in one transaction so rows and parts always agree.
Future<VaultSnapshot> readVaultSnapshot(
  OrbitDatabase db, {
  int opCount = 0,
  List<String> appliedOpIds = const <String>[],
}) =>
    db.transaction(() async {
      final allNodes = await db.allNodes();
      final pendingNodeIds = <String>{};
      final syncedNodeIds = <String>{};
      final syncedVersions = <VersionWithParts>[];
      for (final entry in await db.allVersionsWithParts()) {
        if (isPendingUploadParts(entry.parts)) {
          pendingNodeIds.add(entry.version.nodeId);
        } else {
          syncedNodeIds.add(entry.version.nodeId);
          syncedVersions.add(entry);
        }
      }
      pendingNodeIds.removeAll(syncedNodeIds);
      return VaultSnapshot(
        nodes: pendingNodeIds.isEmpty
            ? allNodes
            : [
                for (final node in allNodes)
                  if (!(node.kind == NodeKind.fileNode &&
                      pendingNodeIds.contains(node.id)))
                    node,
              ],
        versions: syncedVersions,
        opCount: opCount,
        bundles: await db.allBundles(),
        entries: await db.allBundleEntries(),
        appliedOpIds: appliedOpIds,
      );
    });

/// Telegram messages of purged files that still have to be deleted, by chat.
const String pendingRemoteDeletesSettingKey = 'vault.pending_remote_deletes_v1';

enum RemoteDeletionResult { nothing, deleted, kept }

const String localStagedRemotePrefix = 'local-staged:';
const int _opsBatchSize = 200;
const String _pendingSnapshotSettingKey = 'vault.pending_snapshot';
final RegExp _stagedJobIdPattern = RegExp(r'^[0-9a-f]{32}$');

const Map<String, String> _mediaContentTypes = {
  '.mp4': 'video/mp4',
  '.m4v': 'video/mp4',
  '.f4v': 'video/mp4',
  '.mov': 'video/quicktime',
  '.qt': 'video/quicktime',
  '.webm': 'video/webm',
  '.mkv': 'video/x-matroska',
  '.mk3d': 'video/x-matroska',
  '.3gp': 'video/3gpp',
  '.3g2': 'video/3gpp2',
  '.ts': 'video/mp2t',
  '.m2ts': 'video/mp2t',
  '.mts': 'video/mp2t',
  '.flv': 'video/x-flv',
  '.avi': 'video/x-msvideo',
  '.divx': 'video/x-msvideo',
  '.wmv': 'video/x-ms-wmv',
  '.asf': 'video/x-ms-asf',
  '.mpg': 'video/mpeg',
  '.mpeg': 'video/mpeg',
  '.m2v': 'video/mpeg',
  '.vob': 'video/mpeg',
  '.ogv': 'video/ogg',
  '.mka': 'audio/x-matroska',
  '.mp3': 'audio/mpeg',
  '.m4a': 'audio/mp4',
  '.m4b': 'audio/mp4',
  '.aac': 'audio/aac',
  '.wav': 'audio/wav',
  '.wave': 'audio/wav',
  '.ogg': 'audio/ogg',
  '.oga': 'audio/ogg',
  '.opus': 'audio/ogg',
  '.flac': 'audio/flac',
  '.amr': 'audio/amr',
  '.awb': 'audio/amr-wb',
};

/// MIME type for a playable audio or video file name, or null otherwise.
String? mediaContentTypeFor(String name) =>
    _mediaContentTypes[p.extension(name).toLowerCase()];

/// A running loopback stream for one file. [stop] ends the server; the file
/// key stays inside the service and is never exposed here.
class MediaStreamHandle {
  MediaStreamHandle({
    required this.url,
    required this.contentType,
    required Future<void> Function() stop,
  }) : _stop = stop;

  final String url;
  final String contentType;
  final Future<void> Function() _stop;

  Future<void> stop() => _stop();
}

/// Thrown by [VaultService.exportNodeToFile] when the user cancels.
class ExportCancelledException implements Exception {
  const ExportCancelledException();
}

/// Stops one export, even while it waits on a slow download.
class ExportCancellation {
  final Completer<void> _cancelled = Completer<void>();

  void cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }

  /// Completes with [work], or throws as soon as [cancel] is called.
  Future<T> guard<T>(Future<T> work) {
    if (_cancelled.isCompleted) {
      work.ignore();
      throw const ExportCancelledException();
    }
    return Future.any([
      work,
      _cancelled.future.then<T>((_) => throw const ExportCancelledException()),
    ]);
  }
}

class VaultServiceException implements Exception {
  const VaultServiceException(this.message);

  final String message;

  @override
  String toString() => 'VaultServiceException: $message';
}

class ExportManifest {
  const ExportManifest({
    required this.target,
    required this.exported,
    required this.skipped,
    required this.failed,
    this.cancelled = false,
  });

  /// The user stopped it. What was exported before that stays.
  final bool cancelled;
  final Directory target;
  final List<String> exported;
  final List<String> skipped;
  final List<String> failed;
}

/// ENOSPC, which every further file would run into too.
bool isDiskFull(Object error) =>
    error is FileSystemException && error.osError?.errorCode == 28;

/// Where an item is: its folder, name, and whether it is in Trash.
typedef NodePlace = ({String? parentId, String name, bool deleted});

/// What [VaultService.placeMany] did: the changed items' places before and
/// after, and how many of the given items were moved or copied.
typedef PlaceChange = ({
  Map<String, NodePlace> before,
  Map<String, NodePlace> after,
  int count,
});

/// What to do with an item whose name is taken where it goes.
enum ClashChoice { keepBoth, replace, merge, skip }

class NameClash {
  const NameClash({
    required this.id,
    required this.name,
    required this.canMerge,
    this.canReplace = true,
  });

  final String id;
  final String name;

  /// Both items are folders.
  final bool canMerge;
  final bool canReplace;
}

/// Owns the app data flow on top of the database, the storage gateway, and
/// the encrypted metadata channel. Every stored byte stays ciphertext until
/// [exportAll] writes plaintext into a folder the user picked.
class VaultService {
  VaultService({
    required OrbitDatabase db,
    required TelegramGateway gateway,
    required MetadataGateway metadataGateway,
    required VaultSession session,
    required HybridClock Function() clockFactory,
    Directory? appDirectory,
    Directory? vaultRoot,
    Directory? stagingDirectory,
    TelegramGateway? parityGateway,
    ThumbnailGenerator? thumbnailGenerator,
    int metadataCompactionThreshold = 64,
  })  : _db = db,
        _gateway = gateway,
        _parityGateway = parityGateway,
        _session = session,
        _clock = clockFactory,
        _appDirectory = appDirectory,
        _vaultRoot = vaultRoot ?? _vaultRootFor(session, appDirectory),
        _sync = _syncFor(session, metadataGateway),
        _thumbnailCache = _thumbnailCacheFor(session, appDirectory),
        _thumbnailGenerator = thumbnailGenerator ?? ThumbnailGenerator(),
        _metadataCompactionThreshold = metadataCompactionThreshold {
    _stagingDirectory = stagingDirectory ??
        (_vaultRoot == null
            ? null
            : Directory(p.join(_vaultRoot.path, 'staging')));
    if (metadataCompactionThreshold < 0) {
      throw ArgumentError.value(
        metadataCompactionThreshold,
        'metadataCompactionThreshold',
      );
    }
  }

  final OrbitDatabase _db;
  final TelegramGateway _gateway;
  final TelegramGateway? _parityGateway;
  final VaultSession _session;
  final HybridClock Function() _clock;
  final Directory? _appDirectory;
  final Directory? _vaultRoot;
  Directory? _stagingDirectory;
  final MetadataSync _sync;
  final ThumbnailCache? _thumbnailCache;
  final ThumbnailGenerator _thumbnailGenerator;
  late final ThumbnailPipeline _thumbnailPipeline = ThumbnailPipeline(
    peek: (nodeId, {fingerprint}) =>
        _thumbnailCache?.peek(nodeId, fingerprint: fingerprint),
    load: _loadThumbnailWithCancel,
    maxQueued: 96,
    maxConcurrent: 4,
  );
  final StreamController<String> _thumbnailUpdates =
      StreamController<String>.broadcast();
  final Map<String, int> _thumbnailGenerations = <String, int>{};
  int _activePlaybackStreams = 0;
  final List<Completer<void>> _playbackIdleWaiters = <Completer<void>>[];

  /// Emits a node id whenever a real thumbnail is newly stored or invalidated
  /// after playback stops so visible tiles can refresh immediately.
  Stream<String> get thumbnailUpdates => _thumbnailUpdates.stream;
  final int _metadataCompactionThreshold;
  final Random _random = Random.secure();
  final Set<String> _appliedOpIds = <String>{};
  bool _appliedOpIdsLoaded = false;
  Future<void>? _metadataLock;
  int? _knownOpCount;
  bool _snapshotDirty = false;

  /// Overrides or attaches the staging directory holding Stage-1 `<jobId>.enc`
  /// ciphertext files.
  void setStagingDirectory(Directory directory) {
    _stagingDirectory = directory;
  }

  /// Staging directory used to resolve Stage-1 local encrypted files.
  Directory? get stagingDirectory => _stagingDirectory;

  static const String appliedOpIdsSetting = 'vault.applied_op_ids_v1';
  static const int _maxPersistedAppliedOpIds = 4096;

  static MetadataSync _syncFor(
    VaultSession session,
    MetadataGateway metadataGateway,
  ) =>
      MetadataSync(
        gateway: metadataGateway,
        metadataKey: session.metadataKey,
        snapshotKey: session.snapshotKey,
        vaultId: session.vaultId,
      );

  static ThumbnailCache? _thumbnailCacheFor(
    VaultSession session,
    Directory? appDirectory,
  ) {
    if (appDirectory == null) return null;
    return ThumbnailCache(
      Directory(p.join(appDirectory.path, 'orbit', session.vaultId)),
      deriveOrbitKey(session.masterKey, 'thumb'),
    );
  }

  static Directory? _vaultRootFor(
    VaultSession session,
    Directory? appDirectory,
  ) {
    if (appDirectory == null) return null;
    return Directory(p.join(appDirectory.path, 'orbit', session.vaultId));
  }

  /// Vault root holding gateway parts and parity files, when known.
  Directory? get vaultRoot => _vaultRoot;

  /// Optional separate gateway for mirroring and deleting parity shards.
  TelegramGateway? get parityGateway => _parityGateway;

  /// Encrypted thumbnail cache under the vault folder, or null when this
  /// service has no app directory to store it in.
  ThumbnailCache? get thumbnailCache => _thumbnailCache;

  /// Rebuilds the local database from the encrypted metadata channel.
  static Future<RestoreResult> restore(
    OrbitDatabase db,
    VaultSession session,
    TelegramGateway gateway,
    MetadataGateway metadataGateway,
  ) async {
    final sync = _syncFor(session, metadataGateway);
    final result = await sync.restoreInto(db);
    if (!result.foundNothing) {
      try {
        final summary = await sync.loadSummary();
        final snapshot = summary.latestSnapshot;
        final seeded = <String>{
          if (snapshot != null) ...snapshot.appliedOpIds,
          for (final op in summary.ops) op.id,
        };
        if (seeded.isNotEmpty) {
          final list = seeded.length > _maxPersistedAppliedOpIds
              ? seeded
                  .toList()
                  .sublist(seeded.length - _maxPersistedAppliedOpIds)
              : seeded.toList();
          await db.setSetting(appliedOpIdsSetting, jsonEncode(list));
        }
      } on Object {
        // Best effort seeding; restore itself already succeeded.
      }
    }
    return result;
  }

  Future<String> createFolder(String? parentId, String name) async {
    final folderName = _checkedName(name);
    final clock = _clock();
    final id = _randomHex(16);
    await _db.saveNode(
      OrbitNode(
        id: id,
        parentId: parentId,
        name: folderName,
        kind: NodeKind.folder,
        createdClock: clock,
        updatedClock: clock,
      ),
    );
    await _appendOp(
      clock,
      OpKind.createFolder,
      nodeId: id,
      name: folderName,
      parentId: parentId,
    );
    await _saveSnapshot();
    return id;
  }

  Future<String> importFile(
    String? parentId,
    String name,
    List<int> bytes, {
    int partBlockCount = importPartBlockCount,
  }) async {
    if (bytes.length > maxImportBytes) {
      throw const VaultServiceException(
        'That file is larger than the '
        '${maxImportBytes ~/ (1024 * 1024)} MiB demo limit.',
      );
    }
    final fileName = _checkedName(name);
    final clock = _clock();
    final nodeId = _randomHex(16);
    final upload = await uploadFile(
      plaintext: bytes,
      fileKey: _randomBytes(32),
      wrappingKey: _session.filewrapKey,
      dedupSecret: _session.dedupKey,
      blockSize: importBlockSize,
      partBlockCount: partBlockCount,
      uploadId: _randomHex(16),
      nodeId: nodeId,
      gateway: _gateway,
      clockFactory: () => clock,
    );
    await _generateParity(upload.version, upload.parts);
    await _db.saveNodeAndVersion(
      OrbitNode(
        id: nodeId,
        parentId: parentId,
        name: fileName,
        kind: NodeKind.fileNode,
        createdClock: clock,
        updatedClock: clock,
      ),
      upload.version,
      upload.parts,
    );
    await _appendOp(
      clock,
      OpKind.putVersion,
      nodeId: nodeId,
      name: fileName,
      parentId: parentId,
      versionId: upload.version.id,
    );
    await _saveSnapshot();
    return nodeId;
  }

  /// Finalizes an already uploaded version as a live file node, mirroring
  /// [importFile]'s node, version, op, and snapshot writes. Parity is built
  /// before the node is saved so [checkStop] can abort a large finalization
  /// without leaving a half imported file behind.
  ///
  /// When [stagedPlaintext] is provided for an image, a thumbnail is generated
  /// best-effort directly from plaintext and warmed in memory. When
  /// [deferSnapshot] is true, writing the metadata snapshot is deferred until
  /// [flushPendingSnapshot] or the next non-deferred snapshot.
  Future<String> finalizeImport({
    required String? parentId,
    required String name,
    required FileVersion version,
    required List<PartRef> parts,
    required HybridClock clock,
    void Function()? checkStop,
    ParityCollection? parity,
    File? stagedPlaintext,
    bool deferSnapshot = false,
    bool expectExistingNode = false,
  }) async {
    final fileName = _checkedName(name);
    final nodeId = version.nodeId;
    try {
      checkStop?.call();
      await _generateParity(
        version,
        parts,
        checkStop: checkStop,
        collected: parity,
      );
      checkStop?.call();
    } on Object {
      await parity?.discard();
      rethrow;
    }
    var opName = fileName;
    var opParentId = parentId;
    var skippedPurged = false;
    await _db.transaction(() async {
      final existing = await _db.nodeById(nodeId);
      if (existing != null) {
        opName = existing.name;
        opParentId = existing.parentId;
        await _db.saveVersion(version, parts);
      } else if (expectExistingNode) {
        // A Stage-1 node was permanently purged while upload was in flight;
        // do not recreate it on completion.
        skippedPurged = true;
      } else {
        final node = OrbitNode(
          id: nodeId,
          parentId: parentId,
          name: fileName,
          kind: NodeKind.fileNode,
          createdClock: clock,
          updatedClock: clock,
        );
        await _db.saveNodeAndVersion(node, version, parts);
      }
    });
    if (skippedPurged) return nodeId;
    final cache = _thumbnailCache;
    if (stagedPlaintext != null &&
        cache != null &&
        isThumbnailImageName(fileName)) {
      try {
        final thumbGeneration = _thumbnailGenerations[nodeId] ?? 0;
        final thumb = await _thumbnailGenerator.generateFromPlaintextFile(
          name: fileName,
          file: stagedPlaintext,
        );
        if (thumb != null &&
            (_thumbnailGenerations[nodeId] ?? 0) == thumbGeneration) {
          final saved = await _db.nodeById(nodeId);
          final thumbKind = saved?.kind ?? NodeKind.fileNode.index;
          final thumbName = saved?.name ?? opName;
          final thumbPhysical = saved?.updatedPhysical ?? clock.physicalMillis;
          final thumbCounter = saved?.updatedCounter ?? clock.counter;
          final fingerprint =
              '$thumbKind:$thumbName:$thumbPhysical:$thumbCounter';
          await cache.put(
            nodeId,
            thumb.jpegBytes,
            thumb.color,
            fingerprint: fingerprint,
            cacheInMemory: true,
          );
        }
      } on Object {
        // Best effort. Never fail an import because thumbnail generation failed.
      }
    }
    await _appendOp(
      clock,
      OpKind.putVersion,
      nodeId: nodeId,
      name: opName,
      parentId: opParentId,
      versionId: version.id,
    );
    if (deferSnapshot) {
      await _withMetadataLock(() async {
        _snapshotDirty = true;
        await _db.setSetting(_pendingSnapshotSettingKey, '1');
      });
    } else {
      await _saveSnapshot();
    }
    return nodeId;
  }

  /// Saves Stage-1 locally encrypted files so they appear immediately in the
  /// library and can be opened, decrypted, and streamed before upload begins.
  Future<void> stageLocalEncryptedBatch(
    List<
            ({
              String nodeId,
              String? parentId,
              String name,
              FileVersion version,
              String jobId,
              HybridClock clock,
              File? plaintextForThumb,
            })>
        items,
  ) async {
    if (items.isEmpty) return;
    final batchItems =
        <({OrbitNode node, FileVersion version, List<PartRef> parts})>[];
    final thumbCandidates = <({
      OrbitNode node,
      File file,
      int generation,
    })>[];
    for (final item in items) {
      final fileName = _checkedName(item.name);
      if (!_stagedJobIdPattern.hasMatch(item.jobId)) {
        throw const VaultServiceException('Invalid staged upload identifier.');
      }
      final node = OrbitNode(
        id: item.nodeId,
        parentId: item.parentId,
        name: fileName,
        kind: NodeKind.fileNode,
        createdClock: item.clock,
        updatedClock: item.clock,
      );
      final cipherSize =
          item.version.size + item.version.totalBlocks * cipherBlockOverhead;
      final localPart = PartRef(
        versionId: item.version.id,
        partNumber: 1,
        chatId: pendingUploadChatId,
        messageId: 0,
        remoteFileId: '$localStagedRemotePrefix${item.jobId}',
        remoteUniqueId: '',
        offset: 0,
        size: cipherSize,
        blockCount: item.version.totalBlocks,
      );
      batchItems.add((
        node: node,
        version: item.version,
        parts: <PartRef>[localPart],
      ));
      final thumbFile = item.plaintextForThumb;
      if (thumbFile != null &&
          _thumbnailCache != null &&
          isThumbnailImageName(fileName)) {
        thumbCandidates.add((
          node: node,
          file: thumbFile,
          generation: _thumbnailGenerations[item.nodeId] ?? 0,
        ));
      }
    }
    await _db.batchSaveNodesAndVersions(batchItems);
    final cache = _thumbnailCache;
    if (cache == null || thumbCandidates.isEmpty) return;
    for (final candidate in thumbCandidates) {
      try {
        final thumb = await _thumbnailGenerator.generateFromPlaintextFile(
          name: candidate.node.name,
          file: candidate.file,
        );
        if (thumb != null &&
            (_thumbnailGenerations[candidate.node.id] ?? 0) ==
                candidate.generation) {
          final fingerprint =
              '${candidate.node.kind.index}:${candidate.node.name}:'
              '${candidate.node.updatedClock.physicalMillis}:'
              '${candidate.node.updatedClock.counter}';
          await cache.put(
            candidate.node.id,
            thumb.jpegBytes,
            thumb.color,
            fingerprint: fingerprint,
            cacheInMemory: true,
          );
        }
      } on Object {
        // Best effort. Never fail local staging because thumbnail failed.
      }
    }
  }

  /// Removes a Stage-1 local-only node and all local rows attached to it.
  /// Refuses to touch any node that has a synced (non-`pending_upload`)
  /// version.
  Future<void> removeLocalStagedNode(String nodeId) async {
    final versions = await _db.versionsWithPartsForNodes({nodeId});
    if (versions.isEmpty) return;
    if (versions.any((entry) => !isPendingUploadParts(entry.parts))) {
      return;
    }
    await _db.transaction(() async {
      for (final entry in versions) {
        await (_db.delete(_db.parts)
              ..where((row) => row.versionId.equals(entry.version.id)))
            .go();
        await (_db.delete(_db.parityShards)
              ..where((row) => row.versionId.equals(entry.version.id)))
            .go();
        await (_db.delete(_db.paritySets)
              ..where((row) => row.versionId.equals(entry.version.id)))
            .go();
        await (_db.delete(_db.fileVersions)
              ..where((row) => row.id.equals(entry.version.id)))
            .go();
      }
      await (_db.delete(_db.favorites)
            ..where((row) => row.nodeId.equals(nodeId)))
          .go();
      await (_db.delete(_db.hiddenNodes)
            ..where((row) => row.nodeId.equals(nodeId)))
          .go();
      await (_db.delete(_db.playbackPositions)
            ..where((row) => row.nodeId.equals(nodeId)))
          .go();
      await (_db.delete(_db.nodeOcr)..where((row) => row.nodeId.equals(nodeId)))
          .go();
      await (_db.delete(_db.nodeTags)
            ..where((row) => row.nodeId.equals(nodeId)))
          .go();
      await _db.deleteNode(nodeId);
    });
    await _deleteThumbnail(nodeId);
  }

  /// Packs small files into one encrypted bundle stream and imports each
  /// member as its own file node. Members stay in the order given.
  ///
  /// The concatenated plaintext is streamed through the normal block
  /// upload under one fresh bundle file key. The bundle FileVersion id is
  /// `bundle-<uploadId>` and its node id is empty, because a bundle is a
  /// stream, not a file node. Each member keeps its own FileVersion with
  /// no parts. bundle_entries maps the member version id to its offset
  /// and length in the bundle stream. Reads go through that entry.
  ///
  /// [gateway] overrides the upload gateway. The transfer queue passes
  /// its flood-wait gateway so a bundle upload retries the same way a
  /// single file upload does.
  Future<List<String>> importFilesBundled(
    List<({String? parentId, String name, List<int> bytes})> members, {
    TelegramGateway? gateway,
  }) async {
    if (members.isEmpty) return const <String>[];
    final names = [for (final member in members) _checkedName(member.name)];
    var totalBytes = 0;
    for (final member in members) {
      totalBytes += member.bytes.length;
    }
    if (totalBytes > maxBundleImportBytes) {
      throw const VaultServiceException(
        'Those files are larger than the '
        '${maxBundleImportBytes ~/ (1024 * 1024)} MiB bundle limit.',
      );
    }
    final memberVersionIds = [
      for (var i = 0; i < members.length; i++) 'version-${_randomHex(16)}',
    ];
    final memberNodeIds = [
      for (var i = 0; i < members.length; i++) _randomHex(16),
    ];
    final packed = packBundle([
      for (var i = 0; i < members.length; i++)
        BundleInput(
          versionId: memberVersionIds[i],
          bytes: Uint8List.fromList(members[i].bytes),
        ),
    ]);
    final bundleUploadId = _randomHex(16);
    final bundleClock = _clock();
    final upload = await _uploadBundlePlaintext(
      packedBytes: packed.bytes,
      bundleUploadId: bundleUploadId,
      bundleClock: bundleClock,
      gateway: gateway ?? _gateway,
    );
    final bundleMembers = <BundleMember>[];
    final memberClocks = <HybridClock>[];
    for (var i = 0; i < members.length; i++) {
      final clock = _clock();
      memberClocks.add(clock);
      bundleMembers.add(
        BundleMember(
          version: FileVersion(
            id: memberVersionIds[i],
            nodeId: memberNodeIds[i],
            size: members[i].bytes.length,
            blockSize: importBlockSize,
            partBlockCount: importPartBlockCount,
            totalBlocks: upload.version.totalBlocks,
            wrappedFileKey: upload.version.wrappedFileKey,
            dedupHash: dedupHash(_session.dedupKey, members[i].bytes),
            createdClock: clock,
          ),
          entry: packed.entries[i],
        ),
      );
    }
    await _generateParity(upload.version, upload.parts);
    await _db.transaction(() async {
      await _db.saveBundle(
        bundleVersion: upload.version,
        bundleParts: upload.parts,
        members: bundleMembers,
      );
      for (var i = 0; i < members.length; i++) {
        final clock = memberClocks[i];
        await _db.saveNode(
          OrbitNode(
            id: memberNodeIds[i],
            parentId: members[i].parentId,
            name: names[i],
            kind: NodeKind.fileNode,
            createdClock: clock,
            updatedClock: clock,
          ),
        );
      }
    });
    await _emitOps([
      for (var i = 0; i < members.length; i++)
        _PendingOp(
          memberClocks[i],
          OpKind.putVersion,
          nodeId: memberNodeIds[i],
          name: names[i],
          parentId: members[i].parentId,
          versionId: memberVersionIds[i],
        ),
    ]);
    await _saveSnapshot();
    return memberNodeIds;
  }

  /// Streaming low-RAM bundle import from plaintext member [File]s. Concatenates
  /// members in 256 KiB chunks into a temporary file, uploads as one bundle
  /// stream, reuses non-null [nodeId]s to upgrade Stage-1 nodes in place, and
  /// deletes the temporary file on every exit path.
  Future<List<String>> importFilesBundledFromFiles(
    List<
            ({
              String? nodeId,
              String? parentId,
              String name,
              File file,
              int size,
              String? dedupHash,
            })>
        members, {
    TelegramGateway? gateway,
    bool deferSnapshot = false,
  }) =>
      importFilesBundledFromSources(
        [
          for (final member in members)
            (
              nodeId: member.nodeId,
              parentId: member.parentId,
              name: member.name,
              file: member.file,
              encryptedFile: null,
              fileKey: null,
              blockSize: null,
              totalBlocks: null,
              size: member.size,
              dedupHash: member.dedupHash,
            ),
        ],
        gateway: gateway,
        deferSnapshot: deferSnapshot,
      );

  /// Streaming low-RAM bundle import accepting either plaintext [file]s or
  /// Stage-1 pre-encrypted [encryptedFile]s (decrypted block-by-block with
  /// bounded 256 KiB memory).
  Future<List<String>> importFilesBundledFromSources(
    List<
            ({
              String? nodeId,
              String? parentId,
              String name,
              File? file,
              File? encryptedFile,
              Uint8List? fileKey,
              int? blockSize,
              int? totalBlocks,
              int size,
              String? dedupHash,
            })>
        members, {
    TelegramGateway? gateway,
    bool deferSnapshot = false,
    void Function(int index, String dedupHash)? onMemberDedupHash,
    Set<String> expectExistingNodeIds = const {},
    bool Function(int index)? isMemberCancelled,
    void Function(List<int> committedIndices)? onMembersCommitted,
  }) async {
    if (members.isEmpty) return const <String>[];
    final names = [for (final member in members) _checkedName(member.name)];
    var totalBytes = 0;
    for (final member in members) {
      if (member.size < 0) {
        throw const VaultServiceException('Invalid bundle member size.');
      }
      if (member.file == null && member.encryptedFile == null) {
        throw const VaultServiceException('Bundle member has no source file.');
      }
      totalBytes += member.size;
    }
    if (totalBytes > maxBundleImportBytes) {
      throw const VaultServiceException(
        'Those files are larger than the '
        '${maxBundleImportBytes ~/ (1024 * 1024)} MiB bundle limit.',
      );
    }

    final bundleUploadId = _randomHex(16);
    final bundleClock = _clock();
    // Bundles are plaintext until encrypted, so they stay in app storage
    // even when the vault folder is one the user picked.
    final root = _vaultRootFor(_session, _appDirectory) ??
        _vaultRoot ??
        Directory.systemTemp;
    final tempFile = File(p.join(root.path, 'bundle-$bundleUploadId.tmp'));
    final memberVersionIds = [
      for (var i = 0; i < members.length; i++) 'version-${_randomHex(16)}',
    ];
    final memberNodeIds = [
      for (var i = 0; i < members.length; i++)
        members[i].nodeId ?? _randomHex(16),
    ];
    final entries = <BundleEntry>[];
    final memberDedupHashes = <String>[];
    final memberClocks = <HybridClock>[];
    final thumbCandidates = <({
      String nodeId,
      String name,
      File file,
      HybridClock clock,
      int generation,
    })>[];
    final reusedNodeIds = <String>{
      for (final member in members)
        if (member.nodeId != null) member.nodeId!,
    };

    try {
      await tempFile.parent.create(recursive: true);
      final sink = tempFile.openWrite();
      var offset = 0;
      try {
        for (var i = 0; i < members.length; i++) {
          final member = members[i];
          final memberStart = offset;
          String? hash = member.dedupHash;
          final needHash = hash == null;
          final nativeHmac =
              needHash ? startNativeHmacSha256(_session.dedupKey) : null;
          final _BundleDigestSink? fallbackSink =
              (needHash && nativeHmac == null) ? _BundleDigestSink() : null;
          final fallbackInput = (needHash && nativeHmac == null)
              ? crypto.Hmac(crypto.sha256, _session.dedupKey)
                  .startChunkedConversion(fallbackSink!)
              : null;
          var written = 0;
          try {
            final plainFile = member.file;
            if (plainFile != null) {
              final raf = await plainFile.open();
              try {
                final buffer = Uint8List(importBlockSize);
                while (true) {
                  final read = await raf.readInto(buffer);
                  if (read == 0) break;
                  final slice = read == buffer.length
                      ? Uint8List.fromList(buffer)
                      : Uint8List.fromList(buffer.sublist(0, read));
                  sink.add(slice);
                  if (nativeHmac != null) {
                    nativeHmac.add(slice);
                  } else if (fallbackInput != null) {
                    fallbackInput.add(slice);
                  }
                  written += read;
                }
              } finally {
                await raf.close();
              }
            } else {
              final encFile = member.encryptedFile!;
              final key = member.fileKey;
              final bSize = member.blockSize ?? importBlockSize;
              final tBlocks =
                  member.totalBlocks ?? totalBlocksFor(member.size, bSize);
              if (key == null || key.length != 32) {
                throw const VaultServiceException(
                  'Missing encryption key for staged bundle member.',
                );
              }
              final raf = await encFile.open();
              try {
                for (var blockIdx = 0; blockIdx < tBlocks; blockIdx++) {
                  final expectedPlain =
                      plainBlockLengthFor(member.size, bSize, blockIdx);
                  final cipherLen = expectedPlain + cipherBlockOverhead;
                  final cipher = await raf.read(cipherLen);
                  if (cipher.length != cipherLen) {
                    throw StateError(
                      'staged encrypted file ended at block $blockIdx',
                    );
                  }
                  final plain = decryptBlock(key, blockIdx, tBlocks, cipher);
                  sink.add(plain);
                  if (nativeHmac != null) {
                    nativeHmac.add(plain);
                  } else if (fallbackInput != null) {
                    fallbackInput.add(plain);
                  }
                  written += plain.length;
                }
              } finally {
                await raf.close();
              }
            }
            if (written != member.size) {
              throw StateError(
                'bundle member ${member.name} size changed: '
                'expected ${member.size}, read $written',
              );
            }
            if (needHash) {
              final Uint8List digestBytes;
              if (nativeHmac != null) {
                digestBytes = nativeHmac.finish();
              } else {
                fallbackInput!.close();
                final digest = fallbackSink!.value;
                if (digest == null) {
                  throw StateError('dedup hash was not produced');
                }
                digestBytes = Uint8List.fromList(digest.bytes);
              }
              final buffer = StringBuffer();
              for (final byte in digestBytes) {
                buffer.write(byte.toRadixString(16).padLeft(2, '0'));
              }
              hash = buffer.toString();
            }
          } finally {
            nativeHmac?.close();
          }
          entries.add(
            BundleEntry(
              versionId: memberVersionIds[i],
              bundleOffset: memberStart,
              length: written,
            ),
          );
          memberDedupHashes.add(hash);
          onMemberDedupHash?.call(i, hash);
          offset += written;

          final clock = _clock();
          memberClocks.add(clock);
          final plainFile = member.file;
          if (plainFile != null &&
              _thumbnailCache != null &&
              isThumbnailImageName(names[i])) {
            thumbCandidates.add((
              nodeId: memberNodeIds[i],
              name: names[i],
              file: plainFile,
              clock: clock,
              generation: _thumbnailGenerations[memberNodeIds[i]] ?? 0,
            ));
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      final upload = await uploadFileStreaming(
        file: tempFile,
        size: offset,
        fileKey: _randomBytes(32),
        wrappingKey: _session.filewrapKey,
        dedupSecret: _session.dedupKey,
        blockSize: importBlockSize,
        partBlockCount: importPartBlockCount,
        uploadId: bundleUploadId,
        nodeId: '',
        versionId: bundleVersionIdFor(bundleUploadId),
        gateway: gateway ?? _gateway,
        partConcurrency: 2,
        skipPartLookup: true,
        clockFactory: () => bundleClock,
      );

      final bundleMembers = <BundleMember>[
        for (var i = 0; i < members.length; i++)
          BundleMember(
            version: FileVersion(
              id: memberVersionIds[i],
              nodeId: memberNodeIds[i],
              size: members[i].size,
              blockSize: importBlockSize,
              partBlockCount: importPartBlockCount,
              totalBlocks: upload.version.totalBlocks,
              wrappedFileKey: upload.version.wrappedFileKey,
              dedupHash: memberDedupHashes[i],
              createdClock: memberClocks[i],
            ),
            entry: entries[i],
          ),
      ];

      await _generateParity(upload.version, upload.parts);
      final stalePendingVersions = reusedNodeIds.isEmpty
          ? const <VersionWithParts>[]
          : (await _db.versionsWithPartsForNodes(reusedNodeIds))
              .where((entry) => isPendingUploadParts(entry.parts))
              .toList(growable: false);

      final memberOpNames = List<String>.from(names);
      final memberOpParentIds = [for (final member in members) member.parentId];
      final skippedMember = List<bool>.filled(members.length, false);
      await _db.transaction(() async {
        for (final stale in stalePendingVersions) {
          await (_db.delete(_db.parts)
                ..where((row) => row.versionId.equals(stale.version.id)))
              .go();
          await (_db.delete(_db.fileVersions)
                ..where((row) => row.id.equals(stale.version.id)))
              .go();
        }
        final activeBundleMembers = <BundleMember>[];
        for (var i = 0; i < members.length; i++) {
          if (isMemberCancelled?.call(i) ?? false) {
            skippedMember[i] = true;
            continue;
          }
          final existing = await _db.nodeById(memberNodeIds[i]);
          if (existing != null) {
            memberOpNames[i] = existing.name;
            memberOpParentIds[i] = existing.parentId;
            activeBundleMembers.add(bundleMembers[i]);
            continue;
          }
          if (expectExistingNodeIds.contains(memberNodeIds[i])) {
            skippedMember[i] = true;
            continue;
          }
          final clock = memberClocks[i];
          await _db.saveNode(
            OrbitNode(
              id: memberNodeIds[i],
              parentId: members[i].parentId,
              name: names[i],
              kind: NodeKind.fileNode,
              createdClock: clock,
              updatedClock: clock,
            ),
          );
          activeBundleMembers.add(bundleMembers[i]);
        }
        if (activeBundleMembers.isNotEmpty) {
          await _db.saveBundle(
            bundleVersion: upload.version,
            bundleParts: upload.parts,
            members: activeBundleMembers,
          );
        }
      });

      final committedIndices = [
        for (var i = 0; i < members.length; i++)
          if (!skippedMember[i]) i,
      ];
      if (committedIndices.isNotEmpty) {
        await _withMetadataLock(() async {
          _snapshotDirty = true;
          await _db.setSetting(_pendingSnapshotSettingKey, '1');
        });
        onMembersCommitted?.call(committedIndices);
      }

      final cache = _thumbnailCache;
      if (cache != null && thumbCandidates.isNotEmpty) {
        final skippedNodeIds = {
          for (var i = 0; i < members.length; i++)
            if (skippedMember[i]) memberNodeIds[i],
        };
        for (final candidate in thumbCandidates) {
          if (skippedNodeIds.contains(candidate.nodeId)) continue;
          try {
            final thumb = await _thumbnailGenerator.generateFromPlaintextFile(
              name: candidate.name,
              file: candidate.file,
            );
            if (thumb != null &&
                (_thumbnailGenerations[candidate.nodeId] ?? 0) ==
                    candidate.generation) {
              final fingerprint =
                  '${NodeKind.fileNode.index}:${candidate.name}:'
                  '${candidate.clock.physicalMillis}:'
                  '${candidate.clock.counter}';
              await cache.put(
                candidate.nodeId,
                thumb.jpegBytes,
                thumb.color,
                fingerprint: fingerprint,
                cacheInMemory: true,
              );
            }
          } on Object {
            // Best effort. Never fail a bundle import on thumbnail errors.
          }
        }
      }

      final ops = [
        for (var i = 0; i < members.length; i++)
          if (!skippedMember[i] && !(isMemberCancelled?.call(i) ?? false))
            _PendingOp(
              memberClocks[i],
              OpKind.putVersion,
              nodeId: memberNodeIds[i],
              name: memberOpNames[i],
              parentId: memberOpParentIds[i],
              versionId: memberVersionIds[i],
            ),
      ];
      if (ops.isNotEmpty) {
        await _emitOps(ops);
      }
      if (!deferSnapshot && committedIndices.isNotEmpty) {
        await _saveSnapshot();
      }
      return memberNodeIds;
    } finally {
      try {
        if (await tempFile.exists()) await tempFile.delete();
      } on Object {
        // A leftover plaintext temp file is swept with the vault folder.
      }
    }
  }

  /// Streams packed bundle plaintext to the gateway as one bundle version.
  /// The plaintext temp file is deleted on every path out.
  Future<UploadResult> _uploadBundlePlaintext({
    required Uint8List packedBytes,
    required String bundleUploadId,
    required HybridClock bundleClock,
    required TelegramGateway gateway,
  }) async {
    // Bundles are plaintext until encrypted, so they stay in app storage
    // even when the vault folder is one the user picked.
    final root = _vaultRootFor(_session, _appDirectory) ??
        _vaultRoot ??
        Directory.systemTemp;
    final tempFile = File(p.join(root.path, 'bundle-$bundleUploadId.tmp'));
    try {
      await tempFile.parent.create(recursive: true);
      await tempFile.writeAsBytes(packedBytes);
      return await uploadFileStreaming(
        file: tempFile,
        size: packedBytes.length,
        fileKey: _randomBytes(32),
        wrappingKey: _session.filewrapKey,
        dedupSecret: _session.dedupKey,
        blockSize: importBlockSize,
        partBlockCount: importPartBlockCount,
        uploadId: bundleUploadId,
        nodeId: '',
        versionId: bundleVersionIdFor(bundleUploadId),
        gateway: gateway,
        partConcurrency: 2,
        skipPartLookupIfFresh: true,
        clockFactory: () => bundleClock,
      );
    } finally {
      try {
        if (await tempFile.exists()) await tempFile.delete();
      } on Object {
        // A leftover plaintext temp file is swept with the vault folder.
      }
    }
  }

  /// The bundled source for a member version, or null when the version is
  /// stored as a plain file.
  Future<BundledBlockSource?> _bundledSourceFor(
    FileVersion memberVersion, {
    int downloadPriority = 1,
    bool enableStreamingReadAhead = false,
  }) async {
    final row = await _db.bundleEntryForVersion(memberVersion.id);
    if (row == null) return null;
    final bundle = await _db.bundleVersionWithParts(row.bundleId);
    if (bundle == null) {
      throw const VaultServiceException('This file has no stored content.');
    }
    final bundleKey = unwrapFileKey(
      _session.filewrapKey,
      bundle.version.wrappedFileKey,
    );
    return BundledBlockSource(
      bundleParts: bundle.parts,
      bundleVersion: bundle.version,
      fileKey: bundleKey,
      gateway: _gateway,
      entry: BundleEntry(
        versionId: row.versionId,
        bundleOffset: row.bundleOffset,
        length: row.length,
      ),
      downloadPriority: downloadPriority,
      enableStreamingReadAhead: enableStreamingReadAhead,
    );
  }

  /// Writes Reed-Solomon parity for an uploaded version. Each part is one
  /// data shard, padded with zeros to the largest part size, and parts
  /// are grouped into stripes of [parityGroupSize] with
  /// [parityShardCount] parity shards each. A lost part is then one
  /// lost shard in its stripe. Single part versions get no parity.
  /// Parity is local segment storage for now, under
  /// `<vaultRoot>/parity/<versionId>/parity-<i>.bin`.
  /// [checkStop] aborts a pause or cancel: the partial folder is deleted and
  /// the stop is rethrown. Other failures are swallowed, and a version
  /// without a parity row simply reports honestly at repair time.
  /// Starts collecting encrypted parts for parity as an upload runs. Returns
  /// null when this version cannot need parity (fewer than two parts) or the
  /// vault has no local root.
  ParityCollection? beginParityCollection({
    required String versionId,
    required int size,
    required int blockSize,
    required int partBlockCount,
  }) {
    final root = _vaultRoot;
    if (root == null) return null;
    final totalBlocks = totalBlocksFor(size, blockSize);
    final partCount = (totalBlocks + partBlockCount - 1) ~/ partBlockCount;
    if (partCount < 2) return null;
    if (versionId.isEmpty ||
        versionId.contains('/') ||
        versionId.contains('\\') ||
        versionId == '.' ||
        versionId == '..') {
      return null;
    }
    return ParityCollection(
      root: root,
      versionId: versionId,
      partCount: partCount,
      shardSize: partBlockCount * (blockSize + cipherBlockOverhead),
      totalSize: size + totalBlocks * cipherBlockOverhead,
    );
  }

  bool _isSafeVersionId(String id) =>
      id.isNotEmpty &&
      !id.contains('/') &&
      !id.contains('\\') &&
      id != '.' &&
      id != '..';

  Future<void> _generateParity(
    FileVersion version,
    List<PartRef> parts, {
    void Function()? checkStop,
    ParityCollection? collected,
  }) async {
    validateVersionParts(version: version, parts: parts);
    final fileKey = unwrapFileKey(
      _session.filewrapKey,
      version.wrappedFileKey,
    );
    if (parts.length < 2) {
      await verifySinglePart(
        gateway: _gateway,
        version: version,
        part: parts.single,
        fileKey: fileKey,
        checkStop: checkStop,
      );
      return;
    }
    final root = _vaultRoot;
    if (root == null || !_isSafeVersionId(version.id)) {
      await _verifyVersionParts(
        version,
        parts,
        fileKey,
        verified: <int>{},
        checkStop: checkStop,
      );
      return;
    }
    await _generateMultiPartParity(
      version,
      parts,
      fileKey,
      root,
      checkStop: checkStop,
      collected: collected,
    );
  }

  Future<void> _generateMultiPartParity(
    FileVersion version,
    List<PartRef> parts,
    List<int> fileKey,
    Directory root, {
    void Function()? checkStop,
    ParityCollection? collected,
  }) async {
    final verified = <int>{};
    final captured = collected?.capturedPartNumbers ?? const <int>{};
    Directory? directory;
    var aborted = false;
    var paritySaved = false;
    try {
      final sorted = [...parts]
        ..sort((a, b) => a.partNumber.compareTo(b.partNumber));
      final geometry = parityGeometryForParts(sorted);
      directory = Directory(p.join(root.path, 'parity', version.id));
      if (collected != null) {
        final finished = await collected.finish(
          gateway: _gateway,
          sortedParts: sorted,
          checkStop: checkStop,
          onPartDownloaded: (partNumber, bytes) {
            _verifyDownloadedPart(
              version,
              sorted[partNumber - 1],
              bytes,
              fileKey,
            );
            verified.add(partNumber);
          },
        );
        checkStop?.call();
        await _db.saveParitySet(
          versionId: version.id,
          k: parityGroupSize,
          parityCount: parityShardCount,
          shardSize: finished.shardSize,
          totalSize: finished.totalSize,
          shardPaths: finished.shardPaths,
        );
        paritySaved = true;
        await _mirrorParityToGateway(version.id, root, finished.shardPaths);
        return;
      }
      final paths = await _writeDirectParity(
        version,
        sorted,
        fileKey,
        root,
        directory,
        geometry,
        verified,
        checkStop,
      );
      checkStop?.call();
      await _db.saveParitySet(
        versionId: version.id,
        k: parityGroupSize,
        parityCount: parityShardCount,
        shardSize: geometry.shardSize,
        totalSize: geometry.totalSize,
        shardPaths: paths,
      );
      paritySaved = true;
      await _mirrorParityToGateway(version.id, root, paths);
    } on PartVerificationFailure {
      aborted = true;
      rethrow;
    } on TransferCancelled {
      aborted = true;
      rethrow;
    } on TransferPaused {
      aborted = true;
      rethrow;
    } on Object {
      // Best effort parity: still verify any parts parity could not check.
      try {
        await _verifyVersionParts(
          version,
          parts,
          fileKey,
          verified: verified,
          skip: captured,
          checkStop: checkStop,
        );
      } on Object {
        aborted = true;
        rethrow;
      }
    } finally {
      if (collected != null && !paritySaved) {
        await collected.discard();
      } else if (aborted) {
        try {
          await directory?.delete(recursive: true);
        } on Object {
          // A partial parity folder without a row is unreadable and harmless.
        }
      }
    }
  }

  Future<void> _mirrorParityToGateway(
    String versionId,
    Directory root,
    List<String> shardPaths,
  ) async {
    final gateway = _parityGateway;
    if (gateway == null || shardPaths.isEmpty) return;
    if (!isSafeParityVersionId(versionId)) return;
    try {
      final uploadId = parityUploadIdFor(versionId);
      final refs = <PartRef>[];
      for (var index = 0; index < shardPaths.length; index++) {
        final relative = shardPaths[index];
        if (p.isAbsolute(relative) ||
            relative.split(p.separator).contains('..')) {
          return;
        }
        final file = File(p.join(root.path, relative));
        if (!await file.exists()) return;
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) return;
        refs.add(
          await gateway.sendPart(
            uploadId,
            index + 1,
            shardPaths.length,
            bytes,
          ),
        );
      }
      await _db.saveRemoteParity(versionId: versionId, refs: refs);
    } on Object {
      // Remote parity is an optional mirror; local parity and import stay.
    }
  }

  /// Re-reads remote parity refs from the parity gateway after a restore and
  /// caches them in the database for later repairs and purges.
  Future<List<PartRef>> rehydrateRemoteParity(String versionId) async {
    final gateway = _parityGateway;
    if (gateway == null || !isSafeParityVersionId(versionId)) {
      return const <PartRef>[];
    }
    try {
      final refs = await gateway.listPartRefs(parityUploadIdFor(versionId));
      if (refs.isEmpty) return const <PartRef>[];
      final normalized = [
        for (final ref in refs)
          PartRef(
            versionId: versionId,
            partNumber: ref.partNumber,
            chatId: ref.chatId,
            messageId: ref.messageId,
            remoteFileId: ref.remoteFileId,
            remoteUniqueId: ref.remoteUniqueId,
            offset: ref.offset,
            size: ref.size,
            blockCount: ref.blockCount,
          ),
      ];
      await _db.saveRemoteParity(versionId: versionId, refs: normalized);
      return normalized;
    } on Object {
      return const <PartRef>[];
    }
  }

  Future<List<String>> _writeDirectParity(
    FileVersion version,
    List<PartRef> sorted,
    List<int> fileKey,
    Directory root,
    Directory directory,
    ParityGeometry geometry,
    Set<int> verified,
    void Function()? checkStop,
  ) async {
    checkStop?.call();
    if (geometry.shardSize <= 0) return const <String>[];
    const codec = ReedSolomon();
    await directory.create(recursive: true);
    final paths = <String>[];
    var fileIndex = 0;
    for (final stripe in parityStripes(sorted.length, parityGroupSize)) {
      checkStop?.call();
      final shards = <Uint8List>[];
      for (final position in stripe) {
        checkStop?.call();
        final part = sorted[position];
        final bytes = await _gateway.downloadRange(
          part.remoteFileId,
          0,
          part.size,
        );
        if (bytes.length != part.size) {
          throw PartVerificationFailure(
            'version ${version.id} part ${part.partNumber} read was incomplete',
          );
        }
        _verifyDownloadedPart(version, part, bytes, fileKey);
        verified.add(part.partNumber);
        shards.add(
          bytes.length == geometry.shardSize
              ? bytes
              : padToShardSize(bytes, geometry.shardSize),
        );
      }
      final parity = codec.encode(shards, parityShardCount);
      for (final shard in parity) {
        checkStop?.call();
        final relative = p.join(
          'parity',
          version.id,
          'parity-$fileIndex.bin',
        );
        await File(p.join(root.path, relative))
            .writeAsBytes(shard, flush: true);
        paths.add(relative);
        fileIndex++;
      }
    }
    return paths;
  }

  void _verifyDownloadedPart(
    FileVersion version,
    PartRef part,
    Uint8List bytes,
    List<int> fileKey,
  ) {
    verifyPartCipherBytes(
      cipherBytes: bytes,
      fileKey: fileKey,
      blockSize: version.blockSize,
      totalBlocks: version.totalBlocks,
      fileSize: version.size,
      firstBlock: (part.partNumber - 1) * version.partBlockCount,
      blockCount: part.blockCount,
      label: 'version ${version.id} part ${part.partNumber}',
    );
  }

  Future<void> _verifyVersionParts(
    FileVersion version,
    List<PartRef> parts,
    List<int> fileKey, {
    required Set<int> verified,
    Set<int> skip = const <int>{},
    void Function()? checkStop,
  }) async {
    final sorted = [...parts]
      ..sort((a, b) => a.partNumber.compareTo(b.partNumber));
    for (final part in sorted) {
      if (verified.contains(part.partNumber) ||
          skip.contains(part.partNumber)) {
        continue;
      }
      checkStop?.call();
      await verifyStoredPart(
        gateway: _gateway,
        part: part,
        fileKey: fileKey,
        blockSize: version.blockSize,
        totalBlocks: version.totalBlocks,
        fileSize: version.size,
        firstBlock: (part.partNumber - 1) * version.partBlockCount,
        blockCount: part.blockCount,
        checkStop: checkStop,
        label: 'version ${version.id} part ${part.partNumber}',
      );
      verified.add(part.partNumber);
    }
  }

  Future<List<NodeRow>> childrenOf(String? parentId) =>
      _db.childrenOf(parentId);

  /// Every decrypted op, in log order. Rewind replays this without a local
  /// history table.
  Future<List<OrbitOp>> operations() => _sync.loadOps();

  Future<void> rename(String nodeId, String name) async {
    await renameMany({nodeId: name});
  }

  /// Moves a live node under [newParentId] (null is vault root). Name
  /// collisions inside the destination resolve with a unique " (2)" suffix.
  Future<String> move(String nodeId, String? newParentId) async {
    final outcome =
        await _db.transaction(() => _moveLocal(nodeId, newParentId));
    await _emitOps(outcome.ops);
    await _saveSnapshot();
    if (outcome.renamed) await _deleteThumbnail(nodeId);
    return outcome.finalName;
  }

  /// Deep copies a live file or folder into [newParentId]. Returns the new
  /// root node id. Stored parts are shared; parity shard files and bundle
  /// membership are duplicated locally where present.
  Future<String> copyNode(
    String nodeId,
    String? newParentId, {
    String? name,
  }) async {
    final outcome = await _db.transaction(
      () => _copyNodeLocal(nodeId, newParentId, name: name),
    );
    for (final pair in outcome.parityCopies) {
      await _copyParity(pair.$1, pair.$2);
    }
    await _emitOps(outcome.ops);
    await _saveSnapshot();
    return outcome.nodeId;
  }

  /// Copies [nodeId] into its current parent with a unique name.
  Future<String> duplicate(String nodeId) async {
    final outcome = await _db.transaction(() async {
      final node = await _nodeById(nodeId);
      if (node == null || node.isDeleted) {
        throw const VaultServiceException('That item no longer exists.');
      }
      return _copyNodeLocal(nodeId, node.parentId);
    });
    for (final pair in outcome.parityCopies) {
      await _copyParity(pair.$1, pair.$2);
    }
    await _emitOps(outcome.ops);
    await _saveSnapshot();
    return outcome.nodeId;
  }

  Future<List<String>> moveMany(
    Iterable<String> nodeIds,
    String? newParentId,
  ) async {
    final ids = nodeIds.toList();
    if (ids.isEmpty) return const <String>[];
    final names = <String>[];
    final ops = <_PendingOp>[];
    final renamedIds = <String>[];
    await _db.transaction(() async {
      for (final id in ids) {
        final outcome = await _moveLocal(id, newParentId);
        names.add(outcome.finalName);
        ops.addAll(outcome.ops);
        if (outcome.renamed) renamedIds.add(id);
      }
    });
    await _emitOps(ops);
    await _saveSnapshot();
    for (final id in renamedIds) {
      await _deleteThumbnail(id);
    }
    return names;
  }

  Future<List<String>> copyMany(
    Iterable<String> nodeIds,
    String? newParentId,
  ) =>
      _copyEach(nodeIds, (_) async => newParentId);

  /// Copies each item into the folder it is in.
  Future<List<String>> duplicateMany(Iterable<String> nodeIds) =>
      _copyEach(nodeIds, (id) async => (await _nodeById(id))?.parentId);

  Future<List<String>> _copyEach(
    Iterable<String> nodeIds,
    Future<String?> Function(String id) parentOf,
  ) async {
    final ids = nodeIds.toList();
    if (ids.isEmpty) return const <String>[];
    final newIds = <String>[];
    final ops = <_PendingOp>[];
    final parityCopies = <(String, String)>[];
    await _db.transaction(() async {
      for (final id in ids) {
        final outcome = await _copyNodeLocal(id, await parentOf(id));
        newIds.add(outcome.nodeId);
        ops.addAll(outcome.ops);
        parityCopies.addAll(outcome.parityCopies);
      }
    });
    for (final pair in parityCopies) {
      await _copyParity(pair.$1, pair.$2);
    }
    await _emitOps(ops);
    await _saveSnapshot();
    return newIds;
  }

  Future<void> restoreNode(String nodeId) async {
    final outcome = await _db.transaction(() async {
      final node = await _nodeById(nodeId);
      if (node == null) {
        throw const VaultServiceException('That item no longer exists.');
      }
      if (!node.isDeleted) return null;
      return _restoreLocal(node);
    });
    if (outcome == null) return;
    await _emitOps(outcome.ops);
    await _saveSnapshot();
    if (outcome.renamed) await _deleteThumbnail(nodeId);
  }

  Future<List<String>> deleteMany(Iterable<String> nodeIds) async {
    final processed = <String>[];
    final ops = <_PendingOp>[];
    final ids = nodeIds.toList(growable: false);
    if (ids.isEmpty) return const <String>[];
    await _db.transaction(() async {
      final nodes = {
        for (final node in await _db.nodesByIds(ids)) node.id: node
      };
      final seen = <String>{};
      for (final id in ids) {
        if (!seen.add(id)) continue;
        final node = nodes[id];
        if (node == null || node.isDeleted) continue;
        final clock = _clock();
        node.deletedClock = clock;
        node.updatedClock = clock;
        await _db.saveNode(node);
        ops.add(_PendingOp(clock, OpKind.deleteTombstone, nodeId: id));
        processed.add(id);
      }
    });
    if (processed.isEmpty) return const <String>[];
    await _emitOps(ops);
    await _saveSnapshot();
    for (final id in processed) {
      await _deleteThumbnail(id);
    }
    return processed;
  }

  Future<List<String>> restoreMany(Iterable<String> nodeIds) async {
    final restored = <String>[];
    final ops = <_PendingOp>[];
    final renamedIds = <String>[];
    await _db.transaction(() async {
      final seen = <String>{};
      for (final id in nodeIds) {
        if (!seen.add(id)) continue;
        final node = await _nodeById(id);
        if (node == null || !node.isDeleted) continue;
        final outcome = await _restoreLocal(node);
        ops.addAll(outcome.ops);
        if (outcome.renamed) renamedIds.add(id);
        restored.add(id);
      }
    });
    if (restored.isEmpty) return const <String>[];
    await _emitOps(ops);
    await _saveSnapshot();
    for (final id in renamedIds) {
      await _deleteThumbnail(id);
    }
    return restored;
  }

  /// Whether [path] is Orbit's own data, which must not be imported.
  bool ownsPath(String path) {
    final target = _canonicalPath(path);
    return [_appDirectory, _vaultRoot].any(
      (own) =>
          own != null &&
          (p.equals(_canonicalPath(own.path), target) ||
              p.isWithin(_canonicalPath(own.path), target)),
    );
  }

  /// A name like "photo (2).jpg" when [name] is in [used], and adds it there.
  String uniqueName(String name, Set<String> used) => _uniqueName(name, used);

  /// Makes the folders of an import and returns their ids by key. Parents come
  /// before what is in them, and a null parent key means [parentId]. With
  /// `merge`, a folder that already has the name is used, and so are matching
  /// folders inside it.
  Future<Map<String, String>> makeFolders(
    String? parentId,
    List<({String key, String? parentKey, String name, bool merge})> folders,
  ) async {
    if (parentId != null) {
      final parent = await _nodeById(parentId);
      if (parent == null || parent.isDeleted) {
        throw const VaultServiceException('That item no longer exists.');
      }
    }
    final ids = <String, String>{};
    final reused = <String>{};
    final ops = <_PendingOp>[];
    final children = <String?, Map<String, NodeRow>>{};
    final names = <String?, Set<String>>{};
    await _db.transaction(() async {
      for (final folder in folders) {
        final parentKey = folder.parentKey;
        final parent = parentKey == null ? parentId : ids[parentKey]!;
        final there = children[parent] ??=
            parentKey == null || reused.contains(parentKey)
                ? await _childrenByName(parent)
                : const {};
        final used = names[parent] ??= there.keys.toSet();
        final name = _checkedName(folder.name);
        final other = there[name];
        if (other != null &&
            other.kind == NodeKind.folder.index &&
            (folder.merge || reused.contains(parentKey))) {
          ids[folder.key] = other.id;
          reused.add(folder.key);
          continue;
        }
        final clock = _clock();
        final id = _randomHex(16);
        final free = _uniqueName(name, used);
        await _db.saveNode(
          OrbitNode(
            id: id,
            parentId: parent,
            name: free,
            kind: NodeKind.folder,
            createdClock: clock,
            updatedClock: clock,
          ),
        );
        ops.add(
          _PendingOp(
            clock,
            OpKind.createFolder,
            nodeId: id,
            name: free,
            parentId: parent,
          ),
        );
        ids[folder.key] = id;
      }
    });
    if (ops.isNotEmpty) {
      await _emitOps(ops);
      await _saveSnapshot();
    }
    return ids;
  }

  /// Which of [files], sizes by path, have the same content as a file in the
  /// vault. Files in Trash do not count. Only reads files whose size matches.
  Future<Set<String>> alreadyStored(
    Map<String, int> files, {
    bool Function()? cancelled,
  }) async {
    final stored = await _db.liveContentOfSizes(
      files.values.where((size) => size > 0),
    );
    if (stored.isEmpty) return const {};
    final above = await _db.ancestorNodesFor(stored.map((s) => s.parentId));
    bool inTrash(String? id) {
      final seen = <String>{};
      while (id != null && seen.add(id)) {
        final folder = above[id];
        if (folder == null || folder.deletedPhysical != null) return true;
        id = folder.parentId;
      }
      return false;
    }

    final hashes = <int, Set<String>>{};
    for (final file in stored) {
      if (!inTrash(file.parentId)) {
        (hashes[file.size] ??= {}).add(file.dedupHash);
      }
    }
    final found = <String>{};
    for (final MapEntry(key: path, value: size) in files.entries) {
      if (cancelled?.call() ?? false) break;
      final same = hashes[size];
      if (same == null) continue;
      try {
        final hash = await _hashOfFile(File(path));
        if (same.contains(hash)) found.add(path);
      } on FileSystemException {
        // The import itself reports files it cannot read.
      }
    }
    return found;
  }

  Future<String> _hashOfFile(File file) async {
    final native = startNativeHmacSha256(_session.dedupKey);
    if (native == null) {
      final digest = await crypto.Hmac(crypto.sha256, _session.dedupKey)
          .bind(file.openRead())
          .first;
      return digest.toString();
    }
    var finished = false;
    try {
      await for (final chunk in file.openRead()) {
        native.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
      }
      finished = true;
      return [
        for (final byte in native.finish())
          byte.toRadixString(16).padLeft(2, '0'),
      ].join();
    } finally {
      if (!finished) native.close();
    }
  }

  /// Puts [newName] from [parentId] in the place of [oldId], which goes to
  /// Trash. Does nothing if either has changed since.
  Future<void> replaceImported(
    String? parentId, {
    required String oldId,
    required String oldName,
    required String newName,
  }) async {
    final byName = await _childrenByName(parentId);
    final made = byName[newName];
    if (made == null || byName[oldName]?.id != oldId) return;
    await deleteMany([oldId]);
    await renameMany({made.id: oldName});
  }

  /// Which of [nodeIds] would land beside an item with the same name in
  /// [parentId]. Items already there are left out.
  Future<List<NameClash>> clashesIn(
    Iterable<String> nodeIds,
    String? parentId,
  ) async {
    final existing = await _childrenByName(parentId);
    if (existing.isEmpty) return const [];
    final nodes = {
      for (final node in await _db.nodesByIds(nodeIds)) node.id: node,
    };
    return [
      for (final id in nodeIds)
        if (nodes[id] case final node? when node.parentId != parentId)
          // The first of several items with one name gets the question.
          if (existing.remove(node.name) case final other?)
            NameClash(
              id: id,
              name: node.name,
              canMerge: node.kind == NodeKind.folder &&
                  other.kind == NodeKind.folder.index,
            ),
    ];
  }

  Future<Map<String, NodeRow>> _childrenByName(String? parentId) async => {
        for (final row in await _db.childrenOf(parentId)) row.name: row,
      };

  /// Moves or copies items into [parentId], with [choices] for the ones from
  /// [clashesIn]. The rest keep both. Finishes completely or changes nothing.
  ///
  /// Replaced items go to Trash, and so does a folder that was merged away.
  Future<PlaceChange> placeMany(
    Iterable<String> nodeIds,
    String? parentId, {
    required bool copying,
    Map<String, ClashChoice> choices = const {},
  }) async {
    // Null marks items this makes. The order matters for undo: a folder comes
    // before what was moved out of it.
    final touched = <String, NodePlace?>{};
    final ops = <_PendingOp>[];
    final parityCopies = <(String, String)>[];
    final staleThumbnails = <String>[];
    var count = 0;

    Future<void> trash(OrbitNode node) async {
      touched[node.id] ??= _placeOf(node);
      final clock = _clock();
      node.deletedClock = clock;
      node.updatedClock = clock;
      await _db.saveNode(node);
      ops.add(_PendingOp(clock, OpKind.deleteTombstone, nodeId: node.id));
      staleThumbnails.add(node.id);
    }

    Future<void> place(OrbitNode node, String? parent) async {
      if (copying) {
        final outcome = await _copyNodeLocal(node.id, parent);
        touched[outcome.nodeId] = null;
        ops.addAll(outcome.ops);
        parityCopies.addAll(outcome.parityCopies);
      } else {
        touched[node.id] ??= _placeOf(node);
        final outcome = await _moveLocal(node.id, parent);
        ops.addAll(outcome.ops);
        if (outcome.renamed) staleThumbnails.add(node.id);
      }
    }

    Future<void> merge(OrbitNode source, String targetId) async {
      await _validateDestination(source, targetId);
      if (!copying) touched[source.id] ??= _placeOf(source);
      final existing = await _childrenByName(targetId);
      for (final row in await _db.childrenOf(source.id)) {
        final child = (await _nodeById(row.id))!;
        final other = existing[child.name];
        if (other != null &&
            other.id != source.id &&
            child.kind == NodeKind.folder &&
            other.kind == NodeKind.folder.index) {
          await merge(child, other.id);
        } else {
          await place(child, targetId);
        }
      }
      // Read again, because moving items out may have changed it.
      if (!copying) await trash((await _nodeById(source.id))!);
    }

    await _db.transaction(() async {
      final existing = await _childrenByName(parentId);
      for (final id in nodeIds.toSet()) {
        final choice = choices[id] ?? ClashChoice.keepBoth;
        if (choice == ClashChoice.skip) continue;
        final node = await _nodeById(id);
        if (node == null || node.isDeleted) {
          throw const VaultServiceException('That item no longer exists.');
        }
        if (!copying && node.parentId == parentId) continue;
        count++;
        final other =
            choice == ClashChoice.keepBoth || node.parentId == parentId
                ? null
                : existing.remove(node.name);
        if (other == null) {
          await place(node, parentId);
        } else if (choice == ClashChoice.merge &&
            node.kind == NodeKind.folder &&
            other.kind == NodeKind.folder.index) {
          await merge(node, other.id);
        } else {
          await trash((await _nodeById(other.id))!);
          await place(node, parentId);
        }
      }
    });
    for (final (from, to) in parityCopies) {
      await _copyParity(from, to);
    }
    if (ops.isNotEmpty) {
      await _emitOps(ops);
      await _saveSnapshot();
    }
    for (final id in staleThumbnails) {
      await _deleteThumbnail(id);
    }
    final places = await placesOf(touched.keys);
    final before = <String, NodePlace>{};
    final after = <String, NodePlace>{};
    for (final MapEntry(key: id, value: was) in touched.entries) {
      final now = places[id];
      if (now == null || now == was) continue;
      after[id] = now;
      before[id] = was ??
          // Undoing something new moves it to Trash.
          (parentId: now.parentId, name: now.name, deleted: true);
    }
    return (before: before, after: after, count: count);
  }

  /// Where each of [nodeIds] is now. Purged items are left out.
  Future<Map<String, NodePlace>> placesOf(Iterable<String> nodeIds) async => {
        for (final node in await _db.nodesByIds(nodeIds))
          node.id: _placeOf(node),
      };

  static NodePlace _placeOf(OrbitNode node) =>
      (parentId: node.parentId, name: node.name, deleted: node.isDeleted);

  /// Puts items back from [from] to [to], for undo and redo. Changes nothing
  /// when an item is no longer where [from] says. Returns the resulting places,
  /// where a name that was taken since gets a " (2)" suffix.
  Future<Map<String, NodePlace>> changePlaces(
    Map<String, NodePlace> from,
    Map<String, NodePlace> to,
  ) async {
    final result = <String, NodePlace>{};
    final ops = <_PendingOp>[];
    final staleThumbnails = <String>[];
    await _db.transaction(() async {
      final nodes = {
        for (final node in await _db.nodesByIds(from.keys)) node.id: node,
      };
      for (final MapEntry(key: id, value: place) in from.entries) {
        final node = nodes[id];
        if (node == null || _placeOf(node) != place) {
          throw const VaultServiceException(
            'These items have changed since then, so nothing was changed.',
          );
        }
      }
      final usedNames = <String?, Set<String>>{};
      for (final MapEntry(key: id, value: place) in to.entries) {
        final node = nodes[id]!;
        var name = place.name;
        if (!place.deleted) {
          await _validateDestination(node, place.parentId);
          final used = usedNames[place.parentId] ??= {
            for (final sibling in await _db.childrenOf(place.parentId))
              if (!to.containsKey(sibling.id)) sibling.name,
          };
          name = _uniqueName(name, used);
        }
        final moved = node.parentId != place.parentId;
        final renamed = node.name != name;
        final trashed = !node.isDeleted && place.deleted;
        final restored = node.isDeleted && !place.deleted;
        result[id] =
            (parentId: place.parentId, name: name, deleted: place.deleted);
        if (!moved && !renamed && !trashed && !restored) continue;
        final clock = _clock();
        node.parentId = place.parentId;
        node.name = name;
        node.updatedClock = clock;
        if (trashed) node.deletedClock = clock;
        if (restored) node.deletedClock = null;
        await _db.saveNode(node);
        ops.addAll([
          if (restored) _PendingOp(clock, OpKind.restore, nodeId: id),
          if (moved)
            _PendingOp(
              clock,
              OpKind.move,
              nodeId: id,
              parentId: place.parentId,
            ),
          if (renamed) _PendingOp(clock, OpKind.rename, nodeId: id, name: name),
          if (trashed) _PendingOp(clock, OpKind.deleteTombstone, nodeId: id),
        ]);
        if (renamed || trashed) staleThumbnails.add(id);
      }
    });
    if (ops.isEmpty) return result;
    await _emitOps(ops);
    await _saveSnapshot();
    for (final id in staleThumbnails) {
      await _deleteThumbnail(id);
    }
    return result;
  }

  Future<List<String>> purgeMany(Iterable<String> nodeIds) async {
    final ids = nodeIds.toList(growable: false);
    if (ids.isEmpty) return const <String>[];
    final nodes = await _db.nodesByIds(ids);
    final byId = {for (final node in nodes) node.id: node};
    final roots = <String>{};
    final processed = <String>[];
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) continue;
      final node = byId[id];
      if (node == null || !node.isDeleted) continue;
      roots.add(id);
      processed.add(id);
    }
    if (processed.isEmpty) return const <String>[];
    await _purgeAndPublish(roots);
    return processed;
  }

  /// Purges every trashed subtree root in one pass and saves one snapshot.
  Future<void> emptyTrash() async {
    final roots = await trash();
    if (roots.isEmpty) return;
    await _purgeAndPublish({for (final root in roots) root.id});
  }

  Future<List<String>> renameMany(Map<String, String> names) async {
    if (names.isEmpty) return const <String>[];
    final result = <String>[];
    final changedIds = <String>[];
    final parents = <String?>{};
    final ops = <_PendingOp>[];
    await _db.transaction(() async {
      for (final entry in names.entries) {
        final node = await _nodeById(entry.key);
        if (node == null) {
          throw const VaultServiceException('That item no longer exists.');
        }
        final newName = _checkedName(entry.value);
        if (node.name == newName) {
          result.add(node.name);
          continue;
        }
        final clock = _clock();
        node.name = newName;
        node.updatedClock = clock;
        await _db.saveNode(node);
        ops.add(
            _PendingOp(clock, OpKind.rename, nodeId: node.id, name: newName));
        result.add(newName);
        changedIds.add(node.id);
        if (!node.isDeleted) parents.add(node.parentId);
      }
      // Checked at the end, so that items can swap names.
      for (final parent in parents) {
        final used = <String>{};
        final taken = {
          for (final sibling in await _db.childrenOf(parent))
            if (!used.add(sibling.name)) sibling.name,
        };
        for (final id in changedIds) {
          final node = await _nodeById(id);
          if (node!.parentId != parent || !taken.contains(node.name)) continue;
          throw const VaultServiceException(
            'That name is already used in this folder.',
          );
        }
      }
    });
    if (changedIds.isNotEmpty) {
      await _emitOps(ops);
      await _saveSnapshot();
      for (final id in changedIds) {
        await _deleteThumbnail(id);
      }
    }
    return result;
  }

  /// Encrypted metadata ops touching [nodeId], oldest first.
  Future<List<OrbitOp>> nodeHistory(String nodeId) async {
    final ops = await _sync.loadOps();
    return [
      for (final op in ops)
        if (op.nodeId == nodeId) op,
    ];
  }

  Future<StorageSummary> storageSummary() => _db.storageSummary();

  /// Deleted nodes that are the root of a deleted subtree. Purging a root
  /// removes its whole subtree, so nested tombstones are not listed.
  Future<List<OrbitNode>> trash([String? parentId]) =>
      _db.trashRootNodes(parentId: parentId);

  Future<void> delete(String nodeId) async {
    final node = await _nodeById(nodeId);
    if (node == null) {
      throw const VaultServiceException('That item no longer exists.');
    }
    if (node.isDeleted) return;
    final clock = _clock();
    node.deletedClock = clock;
    node.updatedClock = clock;
    await _db.saveNode(node);
    await _appendOp(clock, OpKind.deleteTombstone, nodeId: nodeId);
    await _saveSnapshot();
    await _deleteThumbnail(nodeId);
  }

  /// Deletes a trashed subtree and its local ciphertext. Parts on Telegram
  /// are queued for [deletePurgedRemoteParts]. A part stays while
  /// any other version in the database still points at it, including one in
  /// Trash, so restoring that item cannot yield a broken file. A bundle
  /// stream retires with its last member. Until then its parts stay, and
  /// only the purged member entry row goes.
  Future<void> purge(String nodeId) async {
    final node = await _nodeById(nodeId);
    if (node == null) {
      throw const VaultServiceException('That item no longer exists.');
    }
    if (!node.isDeleted) {
      throw const VaultServiceException('Only trashed items can be purged.');
    }
    await _purgeAndPublish({nodeId});
  }

  final StreamController<void> _remoteDeletionsQueued =
      StreamController.broadcast();

  /// Fires when purged files may still have to be deleted from Telegram.
  Stream<void> get remoteDeletionsQueued => _remoteDeletionsQueued.stream;

  Future<void> _purgeAndPublish(Set<String> rootIds) async {
    try {
      await _purgeSubtrees(rootIds);
      await _saveSnapshot();
    } finally {
      if (_gateway is! LocalGateway) _remoteDeletionsQueued.add(null);
    }
  }

  /// Deletes the Telegram messages of purged files.
  ///
  /// The file list without them is published first, so an interruption never
  /// leaves a listed file without its data. Messages that any version still
  /// uses are skipped. Everything stays if another device changed this vault
  /// in a way this one does not know, because its files may share the data.
  Future<RemoteDeletionResult> deletePurgedRemoteParts({
    void Function(int done, int total)? onProgress,
    bool Function()? shouldStop,
  }) async {
    final gateway = _gateway;
    if (gateway is LocalGateway || gateway is! PartDeletionGateway) {
      return RemoteDeletionResult.nothing;
    }
    final pending = await _pendingRemoteDeletes();
    if (pending.isEmpty) return RemoteDeletionResult.nothing;
    final total = pending.values.fold(0, (sum, ids) => sum + ids.length);
    onProgress?.call(0, total);
    await flushPendingSnapshot();
    if (await _changedElsewhere()) {
      await _forgetRemoteDeletes(pending);
      return RemoteDeletionResult.kept;
    }
    var done = 0;
    for (final MapEntry(key: chatId, value: ids) in pending.entries) {
      for (var start = 0; start < ids.length; start += _remoteDeleteBatch) {
        if (shouldStop?.call() ?? false) return RemoteDeletionResult.nothing;
        final end = start + _remoteDeleteBatch;
        final batch = ids.sublist(start, end < ids.length ? end : ids.length);
        final used = await _db.usedMessageIds(chatId, batch);
        await (gateway as PartDeletionGateway).deletePartRefs([
          for (final id in batch)
            if (!used.contains(id))
              PartRef(
                versionId: '',
                partNumber: 1,
                chatId: chatId,
                messageId: id,
                remoteFileId: '',
                remoteUniqueId: '',
                offset: 0,
                size: 0,
                blockCount: 0,
              ),
        ]);
        await _forgetRemoteDeletes({chatId: batch});
        done += batch.length;
        onProgress?.call(done, total);
      }
    }
    return RemoteDeletionResult.deleted;
  }

  static const int _remoteDeleteBatch = 100;

  Future<Map<String, List<int>>> _pendingRemoteDeletes() async {
    final raw = await _db.getSetting(pendingRemoteDeletesSettingKey);
    if (raw == null || raw.isEmpty) return {};
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(raw) as Map<String, dynamic>).entries)
        key: (value as List).cast<int>(),
    };
  }

  /// Call inside the transaction that removes the rows, so that neither
  /// happens alone.
  Future<void> _queueRemoteDeletes(Iterable<PartRef> refs) async {
    final pending = {
      for (final MapEntry(:key, :value)
          in (await _pendingRemoteDeletes()).entries)
        key: {...value},
    };
    var added = false;
    for (final ref in refs) {
      if (ref.messageId <= 0 || (int.tryParse(ref.chatId) ?? 0) == 0) continue;
      added = (pending[ref.chatId] ??= {}).add(ref.messageId) || added;
    }
    if (!added) return;
    await _savePendingRemoteDeletes(pending);
    await _db.setSetting(_pendingSnapshotSettingKey, '1');
  }

  Future<void> _forgetRemoteDeletes(Map<String, List<int>> finished) =>
      _db.transaction(() async {
        final pending = await _pendingRemoteDeletes();
        await _savePendingRemoteDeletes({
          for (final MapEntry(:key, :value) in pending.entries)
            key: value.toSet().difference({...?finished[key]}),
        });
      });

  Future<void> _savePendingRemoteDeletes(Map<String, Set<int>> pending) =>
      _db.setSetting(
        pendingRemoteDeletesSettingKey,
        jsonEncode({
          for (final MapEntry(:key, :value) in pending.entries)
            if (value.isNotEmpty) key: [...value],
        }),
      );

  /// Whether the channel has changes to items this device does not have.
  /// Deletions cannot need data, and a change to a known item may be our own
  /// whose reply was lost.
  Future<bool> _changedElsewhere() => _withMetadataLock(() async {
        await _ensureAppliedOpIdsLoaded();
        final unknown = {
          for (final op in await _sync.loadOps())
            if (!_appliedOpIds.contains(op.id) &&
                op.kind != OpKind.purge &&
                op.kind != OpKind.deleteTombstone)
              op.nodeId,
        };
        if (unknown.isEmpty) return false;
        final known = {
          for (final node in await _db.nodesByIds(unknown.toList())) node.id,
        };
        return !known.containsAll(unknown);
      });

  Future<void> _purgeSubtrees(Set<String> rootIds) async {
    if (rootIds.isEmpty) return;
    final subtree = await _db.subtreeIds(rootIds);
    final clock = _clock();
    final purgedVersions = await _db.versionsWithPartsForNodes(subtree);
    final purgedVersionIds = {
      for (final entry in purgedVersions) entry.version.id,
    };
    final dyingBundles =
        await _dyingBundlesFor(purgedVersions, purgedVersionIds);
    final deletedVersionIds = {
      ...purgedVersionIds,
      for (final bundle in dyingBundles) bundle.version.id,
    };
    final parityVersionIds = {
      for (final entry in [...purgedVersions, ...dyingBundles])
        if (entry.parts.length >= 2) entry.version.id,
    };
    final candidates = <String>{
      for (final entry in [...purgedVersions, ...dyingBundles])
        for (final part in entry.parts)
          if (part.chatId != pendingUploadChatId) part.remoteFileId,
    };
    final stillReferenced = await _db.externallyReferencedRemoteFileIds(
      candidates,
      deletedVersionIds,
    );

    // Locked so that a file list already being saved cannot count as the one
    // without these files.
    await _withMetadataLock(() => _db.transaction(() async {
          for (final entry in [...purgedVersions, ...dyingBundles]) {
            await (_db.delete(_db.parts)
                  ..where((row) => row.versionId.equals(entry.version.id)))
                .go();
            await (_db.delete(_db.parityShards)
                  ..where((row) => row.versionId.equals(entry.version.id)))
                .go();
            await (_db.delete(_db.paritySets)
                  ..where((row) => row.versionId.equals(entry.version.id)))
                .go();
            await (_db.delete(_db.fileVersions)
                  ..where((row) => row.id.equals(entry.version.id)))
                .go();
          }
          for (final entry in purgedVersions) {
            await (_db.delete(_db.bundleEntries)
                  ..where((row) => row.versionId.equals(entry.version.id)))
                .go();
          }
          for (final bundle in dyingBundles) {
            await (_db.delete(_db.bundleEntries)
                  ..where((row) => row.bundleId.equals(bundle.version.id)))
                .go();
            await (_db.delete(_db.bundles)
                  ..where((row) => row.id.equals(bundle.version.id)))
                .go();
          }
          for (final id in subtree) {
            await (_db.delete(_db.favorites)
                  ..where((row) => row.nodeId.equals(id)))
                .go();
            await (_db.delete(_db.hiddenNodes)
                  ..where((row) => row.nodeId.equals(id)))
                .go();
            await (_db.delete(_db.playbackPositions)
                  ..where((row) => row.nodeId.equals(id)))
                .go();
            await (_db.delete(_db.nodeOcr)
                  ..where((row) => row.nodeId.equals(id)))
                .go();
            await (_db.delete(_db.nodeTags)
                  ..where((row) => row.nodeId.equals(id)))
                .go();
            await _db.deleteNode(id);
          }
          if (_gateway is! LocalGateway) {
            await _queueRemoteDeletes([
              for (final entry in [...purgedVersions, ...dyingBundles])
                for (final part in entry.parts)
                  if (part.chatId != pendingUploadChatId &&
                      !stillReferenced.contains(part.remoteFileId))
                    part,
            ]);
          }
        }));
    await _emitOps([
      for (final id in subtree) _PendingOp(clock, OpKind.purge, nodeId: id),
    ]);
    final gateway = _gateway;
    if (gateway is LocalGateway) {
      await gateway.deleteStoredParts(candidates.difference(stillReferenced));
    }
    await _deleteParityFiles(deletedVersionIds);
    await _deleteRemoteParity(deletedVersionIds, parityVersionIds);
    for (final id in subtree) {
      await _deleteThumbnail(id);
    }
  }

  /// Bundle versions whose every member version is being purged. A bundle
  /// with a surviving entry stays, with its parts.
  Future<List<VersionWithParts>> _dyingBundlesFor(
    List<VersionWithParts> purgedVersions,
    Set<String> purgedVersionIds,
  ) async {
    final affected = <String>{};
    for (final entry in purgedVersions) {
      final row = await _db.bundleEntryForVersion(entry.version.id);
      if (row != null) affected.add(row.bundleId);
    }
    final dying = <VersionWithParts>[];
    for (final bundleId in affected) {
      final entries = await _db.bundleEntriesForBundle(bundleId);
      final survives =
          entries.any((row) => !purgedVersionIds.contains(row.versionId));
      if (survives) continue;
      final bundle = await _db.bundleVersionWithParts(bundleId);
      if (bundle != null) dying.add(bundle);
    }
    return dying;
  }

  /// Serves one live file over a loopback range server. The player seeks by
  /// requesting byte ranges, and only overlapping blocks are decrypted.
  Future<MediaStreamHandle> openMediaStream(String nodeId) =>
      _openMediaStreamInternal(
        nodeId,
        isForegroundPlayback: true,
        downloadPriority: 32,
        enableStreamingReadAhead: true,
        initialChunkBytes: importBlockSize,
        cacheBlocks: 64,
      );

  Future<MediaStreamHandle> _openThumbnailStream(String nodeId) =>
      _openMediaStreamInternal(
        nodeId,
        isForegroundPlayback: false,
        downloadPriority: 4,
        enableStreamingReadAhead: false,
        initialChunkBytes: null,
        cacheBlocks: 16,
      );

  Future<MediaStreamHandle> _openMediaStreamInternal(
    String nodeId, {
    required bool isForegroundPlayback,
    required int downloadPriority,
    required bool enableStreamingReadAhead,
    required int? initialChunkBytes,
    required int cacheBlocks,
  }) async {
    final node = await _nodeById(nodeId);
    final contentType = node == null ? null : mediaContentTypeFor(node.name);
    if (contentType == null) {
      throw const VaultServiceException('This file type cannot be played.');
    }
    final entry = await _currentVersion(nodeId);
    if (entry == null) {
      throw const VaultServiceException('This file has no stored content.');
    }
    final server = LocalStreamServer(
      contentTypeOverrides: <String, String>{
        entry.version.id: contentType,
      },
      initialStreamChunkBytes: initialChunkBytes,
      streamChunkBytes: 1024 * 1024,
    );
    try {
      await server.start();
      final bundled = await _bundledSourceFor(
        entry.version,
        downloadPriority: downloadPriority,
        enableStreamingReadAhead: enableStreamingReadAhead,
      );
      final fileKey = unwrapFileKey(
        _session.filewrapKey,
        entry.version.wrappedFileKey,
      );
      final BlockSource source = bundled ??
          (isPendingUploadParts(entry.parts)
              ? _localSourceFor(entry, fileKey, cacheBlocks: cacheBlocks)
              : GatewayBlockSource(
                  parts: entry.parts,
                  version: entry.version,
                  fileKey: fileKey,
                  gateway: _gateway,
                  cacheBlocks: cacheBlocks,
                  decryptRun: _decryptCipherRun,
                  downloadPriority: downloadPriority,
                  enableStreamingReadAhead: enableStreamingReadAhead,
                ));
      server.registerVersion(entry.version, source);
      final versionId = entry.version.id;
      if (isForegroundPlayback) {
        _activePlaybackStreams++;
      }
      var stopped = false;
      return MediaStreamHandle(
        url: server.streamUrl(versionId),
        contentType: contentType,
        stop: () async {
          if (stopped) return;
          stopped = true;
          server.unregisterVersion(versionId);
          await server.stop();
          if (source is StreamingBlockSource) {
            await (source as StreamingBlockSource).releaseResources();
          }
          if (isForegroundPlayback) {
            if (_activePlaybackStreams > 0) _activePlaybackStreams--;
            if (_activePlaybackStreams == 0 &&
                _playbackIdleWaiters.isNotEmpty) {
              final waiters = _playbackIdleWaiters.toList(growable: false);
              _playbackIdleWaiters.clear();
              for (final waiter in waiters) {
                if (!waiter.isCompleted) waiter.complete();
              }
            }
            if (_thumbnailCache?.peek(nodeId) == null) {
              _thumbnailGenerator.invalidateNode(nodeId);
              _emitThumbnailUpdate(nodeId);
            }
          }
        },
      );
    } on Object {
      try {
        await server.stop();
      } on Object {
        // Preserve the setup failure; the socket close is best effort.
      }
      rethrow;
    }
  }

  void _emitThumbnailUpdate(String nodeId) {
    if (!_thumbnailUpdates.isClosed) {
      _thumbnailUpdates.add(nodeId);
    }
  }

  Future<void> _waitForPlaybackIdle(bool Function()? isCancelled) async {
    while (_activePlaybackStreams > 0) {
      if (isCancelled?.call() == true) return;
      final waiter = Completer<void>();
      _playbackIdleWaiters.add(waiter);
      await Future.any<void>([
        waiter.future,
        Future<void>.delayed(const Duration(milliseconds: 100)),
      ]);
      _playbackIdleWaiters.remove(waiter);
    }
  }

  /// Warms RAM and disk thumbnail cache directly from already-decrypted image
  /// bytes (for example after opening an image in the viewer).
  Future<void> warmThumbnailFromBytes({
    required String nodeId,
    required String name,
    required Uint8List bytes,
  }) async {
    final cache = _thumbnailCache;
    if (cache == null || !isThumbnailImageName(name)) return;
    if (bytes.isEmpty || bytes.length > maxThumbnailSourceBytes) return;
    final existing = cache.peek(nodeId);
    if (existing != null && !existing.isFallback) return;
    final generation = _thumbnailGenerations[nodeId] ?? 0;
    try {
      final entry = await _thumbnailGenerator.generateFromPlaintextBytes(
        name: name,
        bytes: bytes,
      );
      if (entry == null || (_thumbnailGenerations[nodeId] ?? 0) != generation) {
        return;
      }
      final node = await _db.nodeById(nodeId);
      if (node == null || (_thumbnailGenerations[nodeId] ?? 0) != generation) {
        return;
      }
      final fingerprint =
          '${node.kind}:${node.name}:${node.updatedPhysical}:${node.updatedCounter}';
      _thumbnailGenerator.invalidateNode(nodeId);
      await cache.put(
        nodeId,
        entry.jpegBytes,
        entry.color,
        fingerprint: fingerprint,
        cacheInMemory: true,
      );
      _emitThumbnailUpdate(nodeId);
    } on Object {
      // Warming is best effort; viewing never fails because of a thumbnail.
    }
  }

  /// Size of the current version, known without downloading it.
  Future<int?> fileSize(String nodeId) async =>
      (await _currentVersion(nodeId))?.version.size;

  /// Decrypts only the first block, so a large file stays remote.
  Future<Uint8List> readFileHead(String nodeId) async {
    final entry = await _currentVersion(nodeId);
    if (entry == null) {
      throw const VaultServiceException('This file has no stored content.');
    }
    final version = entry.version;
    if (version.size == 0) return Uint8List(0);
    final bundled = await _bundledSourceFor(version);
    if (bundled != null) {
      return bundled.readPlaintextRange(
        0,
        version.size < importBlockSize ? version.size : importBlockSize,
      );
    }
    final fileKey = unwrapFileKey(_session.filewrapKey, version.wrappedFileKey);
    final BlockSource source = isPendingUploadParts(entry.parts)
        ? _localSourceFor(entry, fileKey, cacheBlocks: 1)
        : GatewayBlockSource(
            parts: entry.parts,
            version: version,
            fileKey: fileKey,
            gateway: _gateway,
            cacheBlocks: 1,
          );
    return decryptBlock(
      fileKey,
      0,
      version.totalBlocks,
      await source.readCipherBlock(0),
    );
  }

  Future<Uint8List> readFileBytes(String nodeId) async {
    final entry = await _currentVersion(nodeId);
    if (entry == null) {
      throw const VaultServiceException('This file has no stored content.');
    }
    return _readVersionBytes(entry, downloadPriority: 24);
  }

  /// Synchronous RAM-only peek for [nodeId]. Returns `null` on a miss
  /// without touching disk or the database.
  ThumbnailEntry? peekThumbnail(String nodeId) => _thumbnailCache?.peek(nodeId);

  /// Requests a thumbnail through the bounded LIFO [ThumbnailPipeline].
  /// Warm RAM hits return a [SynchronousFuture] without entering the queue.
  ThumbnailLoadHandle thumbnailHandleFor(
    String nodeId, {
    String? fingerprint,
  }) {
    if (_thumbnailCache == null) return ThumbnailLoadHandle.completed(null);
    return _thumbnailPipeline.request(nodeId, fingerprint: fingerprint);
  }

  /// JPEG thumbnail bytes for [nodeId], or null when none can be made.
  /// A cache hit never touches the stored file, so a broken gateway part
  /// cannot blank a row that already has a thumbnail.
  Future<Uint8List?> thumbnailFor(String nodeId) async {
    final entry = await _loadThumbnailWithCancel(nodeId);
    return entry?.jpegBytes;
  }

  /// The cached thumbnail with its average color, or null on any failure.
  /// Nothing is deleted here, so a miss or a decode error leaves the
  /// stored file and the cache untouched for the next attempt.
  Future<ThumbnailEntry?> thumbnailEntryFor(
    String nodeId, {
    String? fingerprint,
  }) =>
      thumbnailHandleFor(nodeId, fingerprint: fingerprint).future;

  Future<ThumbnailEntry?> _loadThumbnailWithCancel(
    String nodeId, {
    String? fingerprint,
    bool Function()? isCancelled,
  }) async {
    final cache = _thumbnailCache;
    if (cache == null || isCancelled?.call() == true) return null;
    final generation = _thumbnailGenerations[nodeId] ?? 0;
    try {
      var checkedCacheForFingerprint = false;
      if (fingerprint != null) {
        final hit = await cache.get(nodeId, fingerprint: fingerprint);
        if (isCancelled?.call() == true ||
            (_thumbnailGenerations[nodeId] ?? 0) != generation) {
          return null;
        }
        if (hit != null) return hit;
        checkedCacheForFingerprint = true;
      }
      final node = await _db.nodeById(nodeId);
      if (isCancelled?.call() == true ||
          (_thumbnailGenerations[nodeId] ?? 0) != generation) {
        return null;
      }
      if (node == null || node.kind != NodeKind.fileNode.index) return null;
      final nodeFingerprint =
          '${node.kind}:${node.name}:${node.updatedPhysical}:${node.updatedCounter}';
      if (!checkedCacheForFingerprint || nodeFingerprint != fingerprint) {
        final hit = await cache.get(nodeId, fingerprint: nodeFingerprint);
        if (isCancelled?.call() == true ||
            (_thumbnailGenerations[nodeId] ?? 0) != generation) {
          return null;
        }
        if (hit != null) return hit;
      }
      final current = await _currentVersion(nodeId);
      if (current == null ||
          isCancelled?.call() == true ||
          (_thumbnailGenerations[nodeId] ?? 0) != generation) {
        return null;
      }
      final needsRemote = !isPendingUploadParts(current.parts);
      if (needsRemote &&
          _activePlaybackStreams > 0 &&
          _gateway is StreamingDownloadGateway) {
        await _waitForPlaybackIdle(isCancelled);
        if (isCancelled?.call() == true ||
            (_thumbnailGenerations[nodeId] ?? 0) != generation) {
          return null;
        }
      }
      final request = ThumbnailRequest(
        nodeId: nodeId,
        name: node.name,
        versionId: current.version.id,
        size: current.version.size,
        isCancelled: isCancelled,
        readBytes: () => _readVersionBytes(
          current,
          downloadPriority: 4,
          isCancelled: isCancelled,
        ),
        openStream: () async {
          final handle = await _openThumbnailStream(nodeId);
          return ThumbnailMediaStream(url: handle.url, stop: handle.stop);
        },
      );
      if (isCancelled?.call() == true ||
          (_thumbnailGenerations[nodeId] ?? 0) != generation) {
        return null;
      }
      final entry = await _thumbnailGenerator.generate(request);
      if (entry == null ||
          isCancelled?.call() == true ||
          (_thumbnailGenerations[nodeId] ?? 0) != generation) {
        return null;
      }
      if (!entry.isFallback) {
        try {
          await cache.put(
            nodeId,
            entry.jpegBytes,
            entry.color,
            fingerprint: nodeFingerprint,
            cacheInMemory: true,
          );
          _emitThumbnailUpdate(nodeId);
        } on Object {
          // A cache write failure should still show the generated thumbnail.
        }
      }
      return entry;
    } on Object {
      return null;
    }
  }

  Future<Uint8List> _readVersionBytes(
    VersionWithParts entry, {
    int downloadPriority = 1,
    bool Function()? isCancelled,
  }) async {
    final bundled = await _bundledSourceFor(
      entry.version,
      downloadPriority: downloadPriority,
    );
    if (bundled != null) {
      return bundled.readPlaintextRangeStreaming(
        0,
        bundled.plainSize,
        isCancelled: isCancelled,
      );
    }
    final fileKey = unwrapFileKey(
      _session.filewrapKey,
      entry.version.wrappedFileKey,
    );
    if (isPendingUploadParts(entry.parts)) {
      final local = _localSourceFor(entry, fileKey);
      return local.readPlaintextRange(0, local.plainSize);
    }
    return reassemble(
      parts: entry.parts,
      version: entry.version,
      fileKey: fileKey,
      gateway: _gateway,
      downloadPriority: downloadPriority,
      isCancelled: isCancelled,
    );
  }

  Future<void> _deleteParityFiles(Set<String> versionIds) async {
    final root = _vaultRoot;
    if (root == null) return;
    for (final versionId in versionIds) {
      if (versionId.contains('/') ||
          versionId.contains('\\') ||
          versionId == '.' ||
          versionId == '..') {
        continue;
      }
      try {
        final directory = Directory(p.join(root.path, 'parity', versionId));
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      } on Object {
        // Best effort. The version rows are already gone.
      }
    }
  }

  Future<void> _deleteRemoteParity(
    Set<String> deletedVersionIds,
    Set<String> parityVersionIds,
  ) async {
    final gateway = _parityGateway;
    final PartDeletionGateway? deletionGateway =
        gateway is PartDeletionGateway ? gateway as PartDeletionGateway : null;
    if (deletionGateway != null) {
      for (final versionId in parityVersionIds) {
        if (!isSafeParityVersionId(versionId)) continue;
        try {
          List<PartRef>? refs = await _db.remoteParityFor(versionId);
          if (refs == null || refs.isEmpty) {
            final listingGateway = _parityGateway;
            if (listingGateway != null) {
              refs = await listingGateway.listPartRefs(
                parityUploadIdFor(versionId),
              );
            }
          }
          if (refs != null && refs.isNotEmpty) {
            await deletionGateway.deletePartRefs(refs);
          }
        } on Object {
          // Best effort. Local cleanup and encrypted metadata still proceed.
        }
      }
    }
    for (final versionId in deletedVersionIds) {
      try {
        await _db.deleteRemoteParity(versionId);
      } on Object {
        // Best effort cleanup of an encrypted settings row.
      }
    }
  }

  Future<void> _deleteThumbnail(String nodeId) async {
    _thumbnailGenerations[nodeId] = (_thumbnailGenerations[nodeId] ?? 0) + 1;
    _thumbnailPipeline.invalidate(nodeId);
    _thumbnailGenerator.invalidateNode(nodeId);
    final cache = _thumbnailCache;
    if (cache == null) return;
    try {
      await cache.delete(nodeId);
    } on Object {
      // Best effort. The tombstone already landed without the thumbnail.
    }
  }

  /// Writes the decrypted current version to a private temp file with an
  /// unguessable name. The caller owns the file and must delete it with
  /// [deleteTempFile] when done. [fileName] is treated as an untrusted
  /// basename; default names keep the original file extension.
  Future<File> decryptToTempFile(
    String nodeId, {
    Directory? directory,
    String? fileName,
  }) async {
    final node = await _nodeById(nodeId);
    final extension = node == null ? '' : p.extension(node.name);
    final dir = directory ?? Directory.systemTemp;
    await dir.create(recursive: true);
    final randomName = '${_randomHex(16)}$extension';
    final name =
        fileName == null ? randomName : _safeTempBaseName(fileName, randomName);
    final file = File(p.join(dir.path, name));
    await exportNodeToFile(nodeId, file);
    return file;
  }

  /// Streams one decrypted file block by block into [destination]. Any
  /// existing destination is replaced only after all blocks authenticate.
  /// Cancelling throws [ExportCancelledException] and removes the partial file.
  Future<void> exportNodeToFile(
    String nodeId,
    File destination, {
    void Function(int done, int total)? onProgress,
    ExportCancellation? cancellation,
  }) async {
    final entry = await _currentVersion(nodeId);
    if (entry == null) {
      throw const VaultServiceException('This file has no stored content.');
    }
    final parent = destination.parent;
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    final temp = File(
      p.join(parent.path, '.orbit-export-${_randomHex(8)}.tmp'),
    );
    IOSink? sink;
    try {
      sink = temp.openWrite();
      await _writeVersionPlaintext(
        entry,
        sink,
        onProgress: onProgress,
        cancellation: cancellation,
      );
      await sink.flush();
      await sink.close();
      sink = null;
      if (await destination.exists()) {
        await destination.delete();
      }
      await temp.rename(destination.path);
    } on Object {
      try {
        await sink?.close();
      } on Object {
        // Keep the original export error.
      }
      try {
        if (await temp.exists()) await temp.delete();
      } on Object {
        // Best effort cleanup of the partial temp file.
      }
      rethrow;
    }
  }

  Future<void> _writeVersionPlaintext(
    VersionWithParts entry,
    IOSink sink, {
    void Function(int done, int total)? onProgress,
    ExportCancellation? cancellation,
  }) async {
    Future<T> guard<T>(Future<T> work) => cancellation?.guard(work) ?? work;
    var written = 0;
    void report(int bytes) {
      written += bytes;
      onProgress?.call(written, entry.version.size);
    }

    report(0);
    final bundled = await guard(_bundledSourceFor(entry.version));
    if (bundled != null) {
      final total = entry.version.size;
      final chunkSize = entry.version.blockSize > 0
          ? entry.version.blockSize
          : importBlockSize;
      var offset = 0;
      while (offset < total) {
        final remaining = total - offset;
        final take = remaining < chunkSize ? remaining : chunkSize;
        final chunk = await guard(bundled.readPlaintextRange(offset, take));
        if (chunk.length != take) {
          throw StateError('short plaintext read for ${entry.version.id}');
        }
        sink.add(chunk);
        await sink.flush();
        report(chunk.length);
        offset += take;
      }
      return;
    }
    final fileKey = unwrapFileKey(
      _session.filewrapKey,
      entry.version.wrappedFileKey,
    );
    final BlockSource source = isPendingUploadParts(entry.parts)
        ? _localSourceFor(entry, fileKey, cacheBlocks: 1)
        : GatewayBlockSource(
            parts: entry.parts,
            version: entry.version,
            fileKey: fileKey,
            gateway: _gateway,
            cacheBlocks: 1,
          );
    for (var index = 0; index < entry.version.totalBlocks; index++) {
      final cipher = await guard(source.readCipherBlock(index));
      final plain = decryptBlock(
        fileKey,
        index,
        entry.version.totalBlocks,
        cipher,
      );
      sink.add(plain);
      await sink.flush();
      report(plain.length);
    }
  }

  String _safeTempBaseName(String input, String fallback) {
    var name = input.replaceAll('\\', '/');
    final slash = name.lastIndexOf('/');
    if (slash >= 0) name = name.substring(slash + 1);
    name = name.replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '').trim();
    if (name.isEmpty || name == '.' || name == '..') return fallback;
    return name;
  }

  /// Deletes a temp file from [decryptToTempFile], ignoring failures.
  Future<void> deleteTempFile(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on Object {
      // Best effort. A leftover temp file is swept with the system temp dir.
    }
  }

  /// Which of [nodeIds] have a name that is taken in [target] on disk. Folders
  /// there can be merged but not replaced.
  Future<List<NameClash>> exportClashes(
    Iterable<String> nodeIds,
    Directory target,
  ) async {
    _refuseAppDirectory(target);
    final existing = await _namesOnDisk(target);
    final clashes = <NameClash>[];
    for (final node in await _exportOrder(nodeIds)) {
      final other = existing.remove(_safeName(node.name).toLowerCase());
      if (other == null) continue;
      final folder = node.kind == NodeKind.folder;
      final otherFolder = await FileSystemEntity.isDirectory(other);
      clashes.add(
        NameClash(
          id: node.id,
          name: node.name,
          canMerge: folder && otherFolder,
          canReplace: !folder && await FileSystemEntity.isFile(other),
        ),
      );
    }
    return clashes;
  }

  Future<List<OrbitNode>> _exportOrder(Iterable<String> nodeIds) async {
    final nodes = {
      for (final node in await _db.nodesByIds(nodeIds)) node.id: node,
    };
    return [
      for (final id in nodeIds.toSet())
        if (nodes[id] case final node? when !node.isDeleted) node,
    ];
  }

  /// Paths by lower-case name, because Mac disks usually ignore case.
  Future<Map<String, String>> _namesOnDisk(Directory directory) async => {
        await for (final entry in directory.list(followLinks: false))
          p.basename(entry.path).toLowerCase(): entry.path,
      };

  /// Writes [nodeIds] with everything in them as plaintext under [target].
  /// Never overwrites anything that [choices] does not say to replace. One bad
  /// file does not stop the rest, but a full disk does.
  Future<ExportManifest> exportNodes(
    Iterable<String> nodeIds,
    Directory target, {
    Map<String, ClashChoice> choices = const {},
    ExportCancellation? cancellation,
    void Function(int bytes, int files)? onProgress,
  }) async {
    _refuseAppDirectory(target);
    final exported = <String>[];
    final skipped = <String>[];
    final failed = <String>[];
    var bytes = 0;

    Future<void> write(
      NodeKind kind,
      String id,
      String name,
      Directory into,
      Map<String, String> names,
      String prefix,
      ClashChoice choice,
    ) async {
      final safe = _safeName(name);
      final other = names[safe.toLowerCase()];
      final merge = choice == ClashChoice.merge &&
          kind == NodeKind.folder &&
          other != null &&
          await FileSystemEntity.isDirectory(other);
      final replace = choice == ClashChoice.replace &&
          kind == NodeKind.fileNode &&
          other != null &&
          await FileSystemEntity.isFile(other);
      final used = names.keys.toSet();
      final free = merge || replace
          ? safe
          : _uniqueName(safe, used, caseInsensitive: true);
      final path = merge ? other : p.join(into.path, free);
      names[free.toLowerCase()] = path;
      final relative = p.join(prefix, free);
      if (kind == NodeKind.folder) {
        final directory = Directory(path);
        final Map<String, String> inside;
        try {
          await directory.create();
          inside = merge ? await _namesOnDisk(directory) : {};
        } on FileSystemException catch (error) {
          _stopIfFull(error);
          failed.add(relative);
          return;
        }
        for (final row in await _db.childrenOf(id)) {
          await write(
            NodeKind.values[row.kind],
            row.id,
            row.name,
            directory,
            inside,
            relative,
            // Folders inside a merged folder merge too.
            merge && row.kind == NodeKind.folder.index
                ? ClashChoice.merge
                : ClashChoice.keepBoth,
          );
        }
        return;
      }
      var size = 0;
      try {
        await exportNodeToFile(
          id,
          File(path),
          cancellation: cancellation,
          onProgress: (done, total) {
            size = total;
            onProgress?.call(bytes + done, exported.length);
          },
        );
        exported.add(relative);
      } on ExportCancelledException {
        rethrow;
      } on Object catch (error) {
        _stopIfFull(error);
        failed.add(relative);
      }
      bytes += size;
      onProgress?.call(bytes, exported.length);
    }

    var cancelled = false;
    try {
      final names = await _namesOnDisk(target);
      for (final node in await _exportOrder(nodeIds)) {
        final choice = choices[node.id] ?? ClashChoice.keepBoth;
        if (choice == ClashChoice.skip) {
          skipped.add(node.name);
          continue;
        }
        await write(node.kind, node.id, node.name, target, names, '', choice);
      }
    } on ExportCancelledException {
      cancelled = true;
    }
    return ExportManifest(
      target: target,
      exported: exported,
      skipped: skipped,
      failed: failed,
      cancelled: cancelled,
    );
  }

  static void _stopIfFull(Object error) {
    if (isDiskFull(error)) {
      throw const VaultServiceException('There is not enough free space.');
    }
  }

  /// Writes every live file as plaintext under [target], mirroring folder
  /// names. Existing files may be overwritten; nothing is ever deleted.
  Future<ExportManifest> exportAll(Directory target) async {
    _refuseAppDirectory(target);
    target.createSync(recursive: true);
    final manifest = ExportManifest(
      target: target,
      exported: [],
      skipped: await _hiddenPaths(),
      failed: [],
    );
    await _exportChildren(null, target, '', manifest);
    return manifest;
  }

  Future<void> _exportChildren(
    String? parentId,
    Directory directory,
    String prefix,
    ExportManifest manifest,
  ) async {
    final used = <String>{};
    for (final row in await _db.childrenOf(parentId)) {
      final name =
          _uniqueName(_safeName(row.name), used, caseInsensitive: true);
      final relative = prefix.isEmpty ? name : p.join(prefix, name);
      if (row.kind == NodeKind.folder.index) {
        final childDirectory = Directory(p.join(directory.path, name));
        try {
          childDirectory.createSync(recursive: true);
        } on FileSystemException {
          manifest.failed.add(relative);
          continue;
        }
        await _exportChildren(row.id, childDirectory, relative, manifest);
      } else {
        try {
          await exportNodeToFile(row.id, File(p.join(directory.path, name)));
          manifest.exported.add(relative);
        } on Object {
          manifest.failed.add(relative);
        }
      }
    }
  }

  /// Live nodes hidden under a trashed ancestor never enter the walk, so
  /// report them instead of dropping them silently.
  Future<List<String>> _hiddenPaths() async {
    final nodes = await _db.allNodes();
    final byId = {for (final node in nodes) node.id: node};
    final hidden = <String>[];
    for (final node in nodes) {
      if (node.isDeleted || node.kind != NodeKind.fileNode) continue;
      var ancestor = _nearestAncestor(node, byId);
      while (ancestor != null && !ancestor.isDeleted) {
        ancestor = _nearestAncestor(ancestor, byId);
      }
      if (ancestor != null) hidden.add(_pathOf(node, byId));
    }
    hidden.sort();
    return hidden;
  }

  void _refuseAppDirectory(Directory target) {
    final targetPath = _canonicalPath(target.path);
    for (final directory in [_appDirectory, _vaultRoot]) {
      if (directory == null) continue;
      final path = _canonicalPath(directory.path);
      if (p.equals(path, targetPath) || p.isWithin(path, targetPath)) {
        throw const VaultServiceException(
          'Choose an export folder outside the Orbit app data.',
        );
      }
    }
  }

  /// Resolves symlinks in the existing prefix of [path] and normalizes the
  /// rest, so a missing export target still gets a stable containment check.
  String _canonicalPath(String path) {
    var current = p.normalize(p.absolute(path));
    final missing = <String>[];
    while (true) {
      try {
        final resolved = File(current).resolveSymbolicLinksSync();
        return p.normalize(
          missing.isEmpty
              ? resolved
              : p.joinAll([resolved, ...missing.reversed]),
        );
      } on FileSystemException {
        final parent = p.dirname(current);
        if (parent == current) {
          return p.normalize(p.joinAll([current, ...missing.reversed]));
        }
        missing.add(p.basename(current));
        current = parent;
      }
    }
  }

  Future<VersionWithParts?> _currentVersion(String nodeId) =>
      _db.currentVersionWithParts(nodeId);

  Future<OrbitNode?> _nodeById(String nodeId) => _db.orbitNodeById(nodeId);

  Future<T> _withMetadataLock<T>(Future<T> Function() action) async {
    final previous = _metadataLock;
    final gate = Completer<void>();
    _metadataLock = gate.future;
    try {
      if (previous != null) await previous;
      return await action();
    } finally {
      gate.complete();
      if (identical(_metadataLock, gate.future)) {
        _metadataLock = null;
      }
    }
  }

  Future<void> _ensureAppliedOpIdsLoaded() async {
    if (_appliedOpIdsLoaded) return;
    final raw = await _db.getSetting(appliedOpIdsSetting);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is String && item.isNotEmpty) {
              _appliedOpIds.add(item);
            }
          }
        }
      } on FormatException {
        // Ignore corrupt persisted cache and start fresh.
      }
    }
    _appliedOpIdsLoaded = true;
  }

  Future<void> _persistAppliedOpIds() async {
    while (_appliedOpIds.length > _maxPersistedAppliedOpIds) {
      _appliedOpIds.remove(_appliedOpIds.first);
    }
    await _db.setSetting(
      appliedOpIdsSetting,
      jsonEncode(_appliedOpIds.toList(growable: false)),
    );
  }

  Future<void> _emitOps(List<_PendingOp> ops) async {
    if (ops.isEmpty) return;
    await _withMetadataLock(() async {
      await _ensureAppliedOpIdsLoaded();
      for (var start = 0; start < ops.length; start += _opsBatchSize) {
        final end = start + _opsBatchSize < ops.length
            ? start + _opsBatchSize
            : ops.length;
        final chunk = ops.sublist(start, end);
        final orbitOps = <OrbitOp>[
          for (final op in chunk)
            OrbitOp(
              id: _randomHex(16),
              clock: op.clock,
              deviceId: op.clock.deviceId,
              kind: op.kind,
              nodeId: op.nodeId,
              name: op.name,
              parentId: op.parentId,
              versionId: op.versionId,
            ),
        ];
        await _sync.appendOpsBatch(orbitOps);
        for (final orbitOp in orbitOps) {
          _appliedOpIds.add(orbitOp.id);
        }
        final known = _knownOpCount;
        if (known != null) _knownOpCount = known + orbitOps.length;
      }
      await _persistAppliedOpIds();
    });
  }

  Future<void> _appendOp(
    HybridClock clock,
    OpKind kind, {
    required String nodeId,
    String? name,
    String? parentId,
    String? versionId,
  }) =>
      _withMetadataLock(
        () => _appendOpUnlocked(
          clock,
          kind,
          nodeId: nodeId,
          name: name,
          parentId: parentId,
          versionId: versionId,
        ),
      );

  Future<void> _appendOpUnlocked(
    HybridClock clock,
    OpKind kind, {
    required String nodeId,
    String? name,
    String? parentId,
    String? versionId,
  }) async {
    await _ensureAppliedOpIdsLoaded();
    final id = _randomHex(16);
    await _sync.appendOp(
      OrbitOp(
        id: id,
        clock: clock,
        deviceId: clock.deviceId,
        kind: kind,
        nodeId: nodeId,
        name: name,
        parentId: parentId,
        versionId: versionId,
      ),
    );
    _appliedOpIds.add(id);
    await _persistAppliedOpIds();
    final known = _knownOpCount;
    if (known != null) _knownOpCount = known + 1;
  }

  /// Whether a deferred metadata snapshot still needs to be published.
  Future<bool> hasPendingSnapshot() =>
      _withMetadataLock(_hasPendingSnapshotUnlocked);

  Future<bool> _hasPendingSnapshotUnlocked() async =>
      _snapshotDirty ||
      (await _db.getSetting(_pendingSnapshotSettingKey)) == '1';

  /// Writes a deferred metadata snapshot if one or more imports passed
  /// `deferSnapshot: true`. Safe to call when clean.
  Future<void> flushPendingSnapshot() => _withMetadataLock(() async {
        if (!await _hasPendingSnapshotUnlocked()) return;
        try {
          await _saveSnapshotUnlocked();
        } on Object {
          _snapshotDirty = true;
          rethrow;
        }
      });

  Future<void> _saveSnapshot() => _withMetadataLock(_saveSnapshotUnlocked);

  Future<void> _saveSnapshotUnlocked() async {
    await _ensureAppliedOpIdsLoaded();
    final opCount = await _opCount();
    await _sync.saveSnapshot(
      await readVaultSnapshot(
        _db,
        opCount: opCount,
        appliedOpIds: List<String>.unmodifiable(_appliedOpIds),
      ),
    );
    _snapshotDirty = false;
    await _db.setSetting(_pendingSnapshotSettingKey, '0');
    if (_metadataCompactionThreshold > 0 &&
        opCount >= _metadataCompactionThreshold) {
      ({int removed, Set<String>? remainingOpIds})? outcome;
      try {
        outcome = await _sync.compactIfApplied(_appliedOpIds);
      } on Object {
        // Compaction is maintenance. A later snapshot retries it.
      }
      final remainingOpIds = outcome?.remainingOpIds;
      if (remainingOpIds != null) {
        _knownOpCount = remainingOpIds.length;
        if (outcome!.removed > 0) {
          _appliedOpIds.retainAll(remainingOpIds);
          try {
            await _persistAppliedOpIds();
          } on Object {
            // Keep the applied set; compaction retries on the next snapshot.
          }
        }
      } else {
        // Reload op ids from what remains in the channel next time.
        _knownOpCount = null;
      }
    }
  }

  /// Counting ops means decrypting every metadata message. Do it once per
  /// service, then track appends, or every mutation is quadratic.
  Future<int> _opCount() async {
    final known = _knownOpCount;
    if (known != null) return known;
    final ops = await _sync.loadOps();
    _knownOpCount = ops.length;
    return ops.length;
  }

  _LocalEncryptedFileBlockSource _localSourceFor(
    VersionWithParts entry,
    List<int> fileKey, {
    int cacheBlocks = 64,
  }) {
    final remoteId = entry.parts.single.remoteFileId;
    final jobId = remoteId.substring(localStagedRemotePrefix.length);
    if (!_stagedJobIdPattern.hasMatch(jobId)) {
      throw const VaultServiceException('Invalid staged file reference.');
    }
    final primaryDir = _stagingDirectory;
    final fallbackDir = _vaultRoot == null
        ? null
        : Directory(p.join(_vaultRoot.path, 'staging'));
    File? resolved;
    if (primaryDir != null) {
      final candidate = File(p.join(primaryDir.path, '$jobId.enc'));
      if (candidate.existsSync()) resolved = candidate;
    }
    if (resolved == null && fallbackDir != null) {
      final candidate = File(p.join(fallbackDir.path, '$jobId.enc'));
      if (candidate.existsSync()) resolved = candidate;
    }
    if (resolved == null) {
      final base = primaryDir ?? fallbackDir;
      if (base == null) {
        throw const VaultServiceException('Staged local file is unavailable.');
      }
      resolved = File(p.join(base.path, '$jobId.enc'));
    }
    return _LocalEncryptedFileBlockSource(
      file: resolved,
      version: entry.version,
      fileKey: fileKey,
      cacheBlocks: cacheBlocks,
      decryptRun: _decryptCipherRun,
    );
  }

  OrbitNode? _nearestAncestor(OrbitNode node, Map<String, OrbitNode> byId) {
    final parentId = node.parentId;
    return parentId == null ? null : byId[parentId];
  }

  String _pathOf(OrbitNode node, Map<String, OrbitNode> byId) {
    final names = <String>[_safeName(node.name)];
    var parent = _nearestAncestor(node, byId);
    while (parent != null) {
      names.add(_safeName(parent.name));
      parent = _nearestAncestor(parent, byId);
    }
    return p.joinAll(names.reversed.toList());
  }

  Future<({String finalName, bool renamed, List<_PendingOp> ops})> _moveLocal(
    String nodeId,
    String? newParentId,
  ) async {
    final node = await _nodeById(nodeId);
    if (node == null || node.isDeleted) {
      throw const VaultServiceException('That item no longer exists.');
    }
    await _validateDestination(node, newParentId);
    final siblings = await _db.childrenOf(newParentId);
    final used = <String>{
      for (final sibling in siblings)
        if (sibling.id != nodeId) sibling.name,
    };
    final oldName = node.name;
    final finalName = _uniqueName(oldName, used);
    if (node.parentId == newParentId && finalName == oldName) {
      return (finalName: oldName, renamed: false, ops: const <_PendingOp>[]);
    }
    final clock = _clock();
    node.parentId = newParentId;
    node.name = finalName;
    node.updatedClock = clock;
    await _db.saveNode(node);
    final ops = <_PendingOp>[
      _PendingOp(clock, OpKind.move, nodeId: nodeId, parentId: newParentId),
      if (finalName != oldName)
        _PendingOp(clock, OpKind.rename, nodeId: nodeId, name: finalName),
    ];
    return (
      finalName: finalName,
      renamed: finalName != oldName,
      ops: ops,
    );
  }

  Future<void> _validateDestination(
    OrbitNode source,
    String? newParentId,
  ) async {
    if (newParentId == null) return;
    if (newParentId == source.id) {
      throw const VaultServiceException(
        'A folder cannot be placed inside itself.',
      );
    }
    final destination = await _nodeById(newParentId);
    if (destination == null ||
        destination.isDeleted ||
        destination.kind != NodeKind.folder) {
      throw const VaultServiceException(
        'Choose a live folder as the destination.',
      );
    }
    if (source.kind != NodeKind.folder) return;
    OrbitNode? current = destination;
    final seen = <String>{};
    while (current != null && seen.add(current.id)) {
      if (current.id == source.id) {
        throw const VaultServiceException(
          'A folder cannot be placed inside itself.',
        );
      }
      final parentId = current.parentId;
      if (parentId == null) break;
      current = await _nodeById(parentId);
    }
  }

  Future<
      ({
        String nodeId,
        List<_PendingOp> ops,
        List<(String, String)> parityCopies,
      })> _copyNodeLocal(
    String nodeId,
    String? newParentId, {
    String? name,
  }) async {
    final source = await _nodeById(nodeId);
    if (source == null || source.isDeleted) {
      throw const VaultServiceException('That item no longer exists.');
    }
    await _validateDestination(source, newParentId);
    final desired = name == null ? source.name : _checkedName(name);
    final siblings = await _db.childrenOf(newParentId);
    final used = {for (final sibling in siblings) sibling.name};
    final copyName = _uniqueName(desired, used);
    final ops = <_PendingOp>[];
    final parityCopies = <(String, String)>[];
    final newId = await _copySubtreeLocal(
      source,
      newParentId,
      copyName,
      _clock(),
      ops,
      parityCopies,
    );
    return (nodeId: newId, ops: ops, parityCopies: parityCopies);
  }

  Future<String> _copySubtreeLocal(
    OrbitNode source,
    String? newParentId,
    String copyName,
    HybridClock clock,
    List<_PendingOp> ops,
    List<(String, String)> parityCopies,
  ) async {
    final newId = _randomHex(16);
    await _db.saveNode(
      OrbitNode(
        id: newId,
        parentId: newParentId,
        name: copyName,
        kind: source.kind,
        createdClock: clock,
        updatedClock: clock,
      ),
    );
    if (source.kind == NodeKind.folder) {
      ops.add(
        _PendingOp(
          clock,
          OpKind.createFolder,
          nodeId: newId,
          name: copyName,
          parentId: newParentId,
        ),
      );
      final used = <String>{};
      for (final row in await _db.childrenOf(source.id)) {
        if (row.deletedPhysical != null) continue;
        final child = await _nodeById(row.id);
        if (child == null || child.isDeleted) continue;
        final childName = _uniqueName(child.name, used);
        await _copySubtreeLocal(
          child,
          newId,
          childName,
          _clock(),
          ops,
          parityCopies,
        );
      }
      return newId;
    }

    String? newVersionId;
    final sourceEntry = await _db.currentVersionWithParts(source.id);
    if (sourceEntry != null) {
      final version = sourceEntry.version;
      newVersionId = 'version-${_randomHex(16)}';
      await _db.saveVersion(
        FileVersion(
          id: newVersionId,
          nodeId: newId,
          size: version.size,
          blockSize: version.blockSize,
          partBlockCount: version.partBlockCount,
          totalBlocks: version.totalBlocks,
          wrappedFileKey: version.wrappedFileKey,
          dedupHash: version.dedupHash,
          createdClock: version.createdClock,
        ),
        [
          for (final part in sourceEntry.parts)
            PartRef(
              versionId: newVersionId,
              partNumber: part.partNumber,
              chatId: part.chatId,
              messageId: part.messageId,
              remoteFileId: part.remoteFileId,
              remoteUniqueId: part.remoteUniqueId,
              offset: part.offset,
              size: part.size,
              blockCount: part.blockCount,
            ),
        ],
      );
      final bundleEntry = await _db.bundleEntryForVersion(version.id);
      if (bundleEntry != null) {
        await _db.saveBundleEntry(
          BundleEntryRow(
            versionId: newVersionId,
            bundleId: bundleEntry.bundleId,
            bundleOffset: bundleEntry.bundleOffset,
            length: bundleEntry.length,
          ),
        );
      }
      parityCopies.add((version.id, newVersionId));
    }
    ops.add(
      _PendingOp(
        clock,
        OpKind.putVersion,
        nodeId: newId,
        name: copyName,
        parentId: newParentId,
        versionId: newVersionId,
      ),
    );
    return newId;
  }

  Future<void> _copyParity(
    String sourceVersionId,
    String newVersionId,
  ) async {
    final root = _vaultRoot;
    if (root == null) return;
    final parity = await _db.parityFor(sourceVersionId);
    if (parity == null || parity.shardPaths.isEmpty) return;
    final targetDirectory =
        Directory(p.join(root.path, 'parity', newVersionId));
    var saved = false;
    try {
      await targetDirectory.create(recursive: true);
      final newPaths = <String>[];
      for (var i = 0; i < parity.shardPaths.length; i++) {
        final relative = parity.shardPaths[i];
        if (p.isAbsolute(relative) ||
            relative.contains('\\') ||
            p.split(relative).contains('..')) {
          return;
        }
        final source = File(p.join(root.path, relative));
        if (!await source.exists()) return;
        final newRelative = p.join('parity', newVersionId, 'parity-$i.bin');
        final target = File(p.join(root.path, newRelative));
        await target.parent.create(recursive: true);
        await source.copy(target.path);
        newPaths.add(newRelative);
      }
      await _db.saveParitySet(
        versionId: newVersionId,
        k: parity.set.k,
        parityCount: parity.set.parityCount,
        shardSize: parity.set.shardSize,
        totalSize: parity.set.totalSize,
        shardPaths: newPaths,
      );
      saved = true;
    } on Object {
      // Best effort local parity duplication; the copied file still reads.
    } finally {
      if (!saved) {
        try {
          if (await targetDirectory.exists()) {
            await targetDirectory.delete(recursive: true);
          }
        } on Object {
          // Orphan parity files for a version without a row are harmless.
        }
      }
    }
  }

  Future<({bool renamed, List<_PendingOp> ops})> _restoreLocal(
    OrbitNode node,
  ) async {
    final siblings = await _db.childrenOf(node.parentId);
    final used = {for (final sibling in siblings) sibling.name};
    final finalName = _uniqueName(node.name, used);
    final renamed = finalName != node.name;
    final clock = _clock();
    node.deletedClock = null;
    node.name = finalName;
    node.updatedClock = clock;
    await _db.saveNode(node);
    final ops = <_PendingOp>[
      _PendingOp(clock, OpKind.restore, nodeId: node.id),
      if (renamed)
        _PendingOp(clock, OpKind.rename, nodeId: node.id, name: finalName),
    ];
    return (renamed: renamed, ops: ops);
  }

  String _checkedName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const VaultServiceException('Enter a name.');
    }
    return trimmed;
  }

  String _safeName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[/\\\x00]'), '_').trim();
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') return 'untitled';
    return cleaned;
  }

  String _uniqueName(
    String name,
    Set<String> used, {
    bool caseInsensitive = false,
  }) {
    String keyOf(String value) => caseInsensitive ? value.toLowerCase() : value;
    if (used.add(keyOf(name))) return name;
    final extension = p.extension(name);
    final base = p.basenameWithoutExtension(name);
    var suffix = 2;
    var candidate = '$base ($suffix)$extension';
    while (!used.add(keyOf(candidate))) {
      suffix++;
      candidate = '$base ($suffix)$extension';
    }
    return candidate;
  }

  String _randomHex(int byteCount) {
    final buffer = StringBuffer();
    for (var i = 0; i < byteCount; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  Uint8List _randomBytes(int count) => Uint8List.fromList(
        [for (var i = 0; i < count; i++) _random.nextInt(256)],
      );
}

class _BundleDigestSink implements Sink<crypto.Digest> {
  crypto.Digest? value;

  @override
  void add(crypto.Digest data) {
    value = data;
  }

  @override
  void close() {}
}

class _LocalEncryptedFileBlockSource implements BlockSource {
  _LocalEncryptedFileBlockSource({
    required File file,
    required this.version,
    required List<int> fileKey,
    int cacheBlocks = 64,
    BlockRunDecryptor? decryptRun,
  })  : _file = file,
        _fileKey = Uint8List.fromList(fileKey),
        _cacheBlocks = cacheBlocks < 1 ? 1 : cacheBlocks,
        _decryptRun = decryptRun;

  final File _file;
  final FileVersion version;
  final Uint8List _fileKey;
  final int _cacheBlocks;
  final BlockRunDecryptor? _decryptRun;
  final LinkedHashMap<int, Uint8List> _plaintextCache =
      LinkedHashMap<int, Uint8List>();

  @override
  int get plainSize => version.size;

  int get _cipherSize =>
      version.size + version.totalBlocks * cipherBlockOverhead;

  int get _cipherStride => version.blockSize + cipherBlockOverhead;

  int _cipherOffset(int blockIndex) => blockIndex * _cipherStride;

  int _cipherBlockLength(int blockIndex) {
    final plainStart = blockIndex * version.blockSize;
    final remaining = version.size - plainStart;
    final plainLength = version.size == 0
        ? 0
        : (remaining < version.blockSize ? remaining : version.blockSize);
    return plainLength + cipherBlockOverhead;
  }

  @override
  Future<Uint8List> readCipherBlock(int blockIndex) {
    if (blockIndex < 0 || blockIndex >= version.totalBlocks) {
      throw RangeError.range(
        blockIndex,
        0,
        version.totalBlocks - 1,
        'blockIndex',
      );
    }
    return fetchCipherRange(
      _cipherOffset(blockIndex),
      _cipherBlockLength(blockIndex),
    );
  }

  @override
  Future<Uint8List> fetchCipherRange(int offset, int length) async {
    if (offset < 0) throw RangeError.value(offset, 'offset');
    if (length < 0) throw RangeError.value(length, 'length');
    if (offset + length > _cipherSize) {
      throw RangeError('cipher range out of bounds');
    }
    if (length == 0) return Uint8List(0);
    final raf = await _file.open();
    try {
      await raf.setPosition(offset);
      final bytes = await raf.read(length);
      if (bytes.length != length) {
        throw GatewayFailure(
          'short local cipher read: ${bytes.length} of $length bytes',
        );
      }
      return bytes;
    } finally {
      await raf.close();
    }
  }

  void _cachePut(int blockIndex, Uint8List plain) {
    _plaintextCache.remove(blockIndex);
    _plaintextCache[blockIndex] = plain;
    while (_plaintextCache.length > _cacheBlocks) {
      _plaintextCache.remove(_plaintextCache.keys.first);
    }
  }

  Uint8List? _cacheGet(int blockIndex) {
    final value = _plaintextCache.remove(blockIndex);
    if (value == null) return null;
    _plaintextCache[blockIndex] = value;
    return value;
  }

  Future<Map<int, Uint8List>> _fetchAndDecryptRun(
    int firstIndex,
    int lastIndex,
  ) async {
    final cipherStart = _cipherOffset(firstIndex);
    final cipherEnd = _cipherOffset(lastIndex) + _cipherBlockLength(lastIndex);
    final cipher = await fetchCipherRange(cipherStart, cipherEnd - cipherStart);
    final result = <int, Uint8List>{};
    final decryptRun = _decryptRun;
    if (decryptRun != null) {
      final plains = await decryptRun(
        fileKey: _fileKey,
        firstIndex: firstIndex,
        totalBlocks: version.totalBlocks,
        blockSize: version.blockSize,
        plainSize: version.size,
        cipherRun: cipher,
      );
      final expected = lastIndex - firstIndex + 1;
      for (var i = 0; i < expected; i++) {
        final index = firstIndex + i;
        _cachePut(index, plains[i]);
        result[index] = plains[i];
      }
      return result;
    }
    var offset = 0;
    for (var index = firstIndex; index <= lastIndex; index++) {
      final blockLen = _cipherBlockLength(index);
      final plain = decryptBlock(
        _fileKey,
        index,
        version.totalBlocks,
        Uint8List.sublistView(cipher, offset, offset + blockLen),
      );
      offset += blockLen;
      _cachePut(index, plain);
      result[index] = plain;
    }
    return result;
  }

  @override
  Future<void> prefetchRange(int start, int length) async {
    if (start < 0 ||
        length <= 0 ||
        version.size == 0 ||
        start >= version.size) {
      return;
    }
    try {
      await readPlaintextRange(start, min(length, version.size - start));
    } on Object {
      // Prefetch is best effort.
    }
  }

  @override
  Future<Uint8List> readPlaintextRange(int start, int length) async {
    if (start < 0) throw ArgumentError.value(start, 'start');
    if (length < 0) throw ArgumentError.value(length, 'length');
    if (start > version.size) {
      throw RangeError.range(start, 0, version.size, 'start');
    }
    if (length == 0 || version.size == 0) return Uint8List(0);
    final end = min(start + length, version.size);
    final indices = blockIndicesOverlapping(
      start,
      end - start,
      version.blockSize,
      version.size,
    );
    if (indices.isEmpty) return Uint8List(0);
    final out = Uint8List(end - start);
    for (var groupStart = 0;
        groupStart < indices.length;
        groupStart += _cacheBlocks) {
      final groupEnd = min(groupStart + _cacheBlocks, indices.length);
      final ready = <int, Uint8List>{};
      final missing = <int>[];
      for (var pos = groupStart; pos < groupEnd; pos++) {
        final index = indices[pos];
        final cached = _cacheGet(index);
        if (cached != null) {
          ready[index] = cached;
        } else {
          missing.add(index);
        }
      }
      var pos = 0;
      while (pos < missing.length) {
        final first = missing[pos];
        var last = first;
        while (pos + 1 < missing.length && missing[pos + 1] == last + 1) {
          pos++;
          last = missing[pos];
        }
        ready.addAll(await _fetchAndDecryptRun(first, last));
        pos++;
      }
      for (var idxPos = groupStart; idxPos < groupEnd; idxPos++) {
        final index = indices[idxPos];
        final plain = ready[index]!;
        final blockStart = index * version.blockSize;
        final from = max(start, blockStart);
        final to = min(end, blockStart + plain.length);
        if (to <= from) continue;
        out.setRange(from - start, to - start, plain, from - blockStart);
      }
    }
    return out;
  }
}

class _PendingOp {
  const _PendingOp(
    this.clock,
    this.kind, {
    required this.nodeId,
    this.name,
    this.parentId,
    this.versionId,
  });

  final HybridClock clock;
  final OpKind kind;
  final String nodeId;
  final String? name;
  final String? parentId;
  final String? versionId;
}

int _blockCountForCipherRun({
  required int firstIndex,
  required int totalBlocks,
  required int blockSize,
  required int plainSize,
  required int cipherRunLength,
}) {
  if (cipherRunLength == 0) return 0;
  if (cipherRunLength < 0 ||
      blockSize <= 0 ||
      totalBlocks <= 0 ||
      firstIndex < 0 ||
      firstIndex >= totalBlocks) {
    throw CryptoFailure(
      'invalid cipher run geometry '
      '(firstIndex=$firstIndex, totalBlocks=$totalBlocks, '
      'blockSize=$blockSize, cipherRunLength=$cipherRunLength)',
    );
  }
  var consumed = 0;
  var blockCount = 0;
  for (var index = firstIndex; index < totalBlocks; index++) {
    final plainStart = index * blockSize;
    final remaining = plainSize - plainStart;
    if (plainSize > 0 && remaining <= 0) {
      throw CryptoFailure('cipher run exceeds file bounds at block $index');
    }
    final plainLen =
        plainSize == 0 ? 0 : (remaining < blockSize ? remaining : blockSize);
    final cipherLen = plainLen + cipherBlockOverhead;
    consumed += cipherLen;
    blockCount++;
    if (consumed == cipherRunLength) return blockCount;
    if (consumed > cipherRunLength) {
      throw CryptoFailure(
        'cipher run truncated at block $index '
        '(expected $consumed bytes, got $cipherRunLength)',
      );
    }
  }
  throw CryptoFailure(
    'cipher run length mismatch '
    '(consumed $consumed bytes through block ${totalBlocks - 1}, '
    'got $cipherRunLength)',
  );
}

Future<List<Uint8List>> _decryptCipherRun({
  required Uint8List fileKey,
  required int firstIndex,
  required int totalBlocks,
  required int blockSize,
  required int plainSize,
  required Uint8List cipherRun,
}) {
  final blockCount = _blockCountForCipherRun(
    firstIndex: firstIndex,
    totalBlocks: totalBlocks,
    blockSize: blockSize,
    plainSize: plainSize,
    cipherRunLength: cipherRun.length,
  );
  if (blockCount == 0 && cipherRun.isEmpty) {
    return Future<List<Uint8List>>.value(const <Uint8List>[]);
  }
  return CryptoWorker.instance.decryptContiguousRun(
    fileKey: fileKey,
    firstBlockIndex: firstIndex,
    blockCount: blockCount,
    totalBlocks: totalBlocks,
    blockSize: blockSize,
    fileSize: plainSize,
    cipherBytes: cipherRun,
  );
}
