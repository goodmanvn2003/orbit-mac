import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart' show TableUpdateQuery;

import '../core_models/background_work.dart';
import '../core_models/models.dart';
import '../db/database.dart';
import '../telegram_gateway/gateway.dart';
import 'metadata_sync.dart';
import 'secret_store.dart';
import 'telegram_migration.dart' show uploadIdForVersionId;
import 'vault_environment.dart';
import 'vault_service.dart';

const String syncPausedSettingKey = 'sync.paused_v1';
const String syncChatIdSettingKey = 'sync.chat_id_v1';
const String syncLastSuccessSettingKey = 'sync.last_success_ms_v1';

/// What this engine has posted to the channel, see [_History].
const String syncHistorySettingKey = 'sync.history_v2';

/// Written by the first builds with sync, which posted full lists only.
const String _legacyDigestSettingKey = 'sync.published_digest_v1';

/// When to post the full file list again instead of only the changes.
///
/// A restore reads a limited number of recent channel messages, and the full
/// list must be among them, so it cannot be left to age. Restores also stay
/// quick when few changes follow it.
class SyncListLimits {
  const SyncListLimits({
    this.changeMessages = 50,
    this.uploadedParts = 1000,
    this.changeBytes = 512 * 1024,
  });

  final int changeMessages;
  final int uploadedParts;

  /// Largest single change message.
  final int changeBytes;
}

enum SyncPhase {
  off,

  /// On, but nobody is signed in. Nothing uploads.
  notConnected,
  paused,
  syncing,

  /// Retries on its own: offline, a backup rule, or a Telegram rate limit.
  waiting,
  needsAttention,

  /// Files and history are both on Telegram.
  upToDate,
}

enum SyncProblem {
  /// The Telegram session could not be opened, usually after signing out.
  connection,

  /// Another device wrote to this vault's channel.
  changedElsewhere,

  /// Repeated upload failures.
  upload,
}

class SyncStatus {
  const SyncStatus(
    this.phase, {
    this.done = 0,
    this.total = 0,
    this.lastSuccess,
    this.problem,
  });

  final SyncPhase phase;
  final int done;
  final int total;

  /// When files and history were last complete on Telegram.
  final DateTime? lastSuccess;
  final SyncProblem? problem;
}

/// Another device wrote to the channel, so posting would hide its changes.
class SyncConflictException implements Exception {
  const SyncConflictException();
}

class _SyncStopped implements Exception {
  const _SyncStopped();
}

/// A backup rule, such as Wi-Fi only, started to block mid-pass.
class _SyncBlocked implements Exception {
  const _SyncBlocked();
}

/// One-way backup of a local vault to a private Telegram channel.
///
/// The local vault stays the main copy. Each pass compares it with
/// [SyncParts]: missing encrypted parts are uploaded first, then the changes
/// to the file list that point at them, and only then are parts of permanently
/// deleted files removed. The channel therefore always holds a complete
/// restore point. See [SyncListLimits] for when the full list is posted.
class TelegramSyncEngine {
  TelegramSyncEngine({
    required OrbitDatabase db,
    required VaultSession session,
    required TelegramGateway localGateway,
    required TelegramCredentialStore credentialStore,
    required TelegramEnvironmentOpener opener,
    required Directory support,
    required Directory privateRoot,
    Future<bool> Function()? canRun,
    this.debounce = const Duration(seconds: 5),
    this.retryDelay = const Duration(seconds: 30),
    this.listLimits = const SyncListLimits(),
  })  : _db = db,
        _session = session,
        _local = localGateway,
        _credentials = credentialStore,
        _opener = opener,
        _support = support,
        _privateRoot = privateRoot,
        _canRun = canRun ?? (() async => true);

  static const int _failuresBeforeAttention = 3;
  static const Duration _maxRetryDelay = Duration(minutes: 15);

  final OrbitDatabase _db;
  final VaultSession _session;
  final TelegramGateway _local;
  final TelegramCredentialStore _credentials;
  final TelegramEnvironmentOpener _opener;
  final Directory _support;
  final Directory _privateRoot;
  final Future<bool> Function() _canRun;
  final Duration debounce;
  final Duration retryDelay;
  final SyncListLimits listLimits;

  final StreamController<SyncStatus> _statuses = StreamController.broadcast();
  SyncStatus _status = const SyncStatus(SyncPhase.off);
  StreamSubscription<void>? _changes;
  Timer? _timer;
  Future<void>? _pass;
  TelegramGatewayBundle? _bundle;
  var _again = false;
  var _stop = false;
  var _disposed = false;
  var _released = false;
  var _enabled = false;
  var _failures = 0;

  SyncStatus get status => _status;

  /// The current status, then every change.
  Stream<SyncStatus> watch() => Stream.multi((listener) {
        listener.add(_status);
        final changes =
            _statuses.stream.listen(listener.add, onDone: listener.close);
        listener.onCancel = changes.cancel;
      });

  /// Whether Telegram may still hold a copy, including after sync is off.
  Future<bool> hasRemoteCopy() async =>
      await _setting(syncChatIdSettingKey) != null;

  Future<bool> isEnabled() async =>
      _enabled = await _db.getSetting(syncEnabledSettingKey) == '1';

  Future<void> start() async {
    _changes ??= _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _db.nodes,
            _db.fileVersions,
            _db.parts,
            _db.bundles,
            _db.bundleEntries,
          ]),
        )
        .listen((_) => _schedule(debounce));
    await syncNow();
  }

  Future<void> setEnabled(bool enabled) async {
    await _db.setSetting(syncEnabledSettingKey, enabled ? '1' : '0');
    if (enabled) {
      await _db.setSetting(syncPausedSettingKey, '0');
    } else {
      await _halt();
    }
    _failures = 0;
    await syncNow();
  }

  Future<void> setPaused(bool paused) async {
    await _db.setSetting(syncPausedSettingKey, paused ? '1' : '0');
    if (paused) await _halt();
    _failures = 0;
    await syncNow();
  }

  /// Stops work and closes Telegram, whose files allow one user at a time.
  /// Call before opening the sign-in screen, then [syncNow] afterwards.
  Future<void> release() {
    _released = true;
    return _halt();
  }

  /// Runs passes until the vault and Telegram match or something stops them.
  Future<void> syncNow() {
    if (_disposed) return Future.value();
    _released = false;
    _timer?.cancel();
    final running = _pass;
    if (running != null) {
      _again = true;
      return running;
    }
    _stop = false;
    return _pass = _run().whenComplete(() {
      _pass = null;
      // A change that arrived after the last comparison still needs a pass.
      if (_again && !_stop && _timer?.isActive != true) _schedule(debounce);
    });
  }

  /// Removes the Telegram copy. Turn sync off first. The history goes before
  /// the files, so an interrupted removal never leaves a broken backup.
  Future<void> deleteRemoteCopy() async {
    if (await isEnabled()) throw StateError('sync is still on');
    await _halt();
    final chatId = await _setting(syncChatIdSettingKey);
    if (chatId == null) return;
    try {
      final bundle = await _open(chatId);
      if (bundle == null) {
        throw const GatewayFailure('telegram is not connected');
      }
      final metadata = _tracked(bundle.buildMetadata(chatId));
      await _checkOwnHistory(metadata);
      await metadata.deleteMessages(await metadata.messageIdsFrom(null));
      await _deleteParts(bundle.gateway, await _rows());
      for (final key in const [
        syncChatIdSettingKey,
        syncHistorySettingKey,
        _legacyDigestSettingKey,
        syncLastSuccessSettingKey,
      ]) {
        await _db.setSetting(key, '');
      }
      await _db.delete(_db.syncItems).go();
    } finally {
      await _closeBundle();
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await _changes?.cancel();
    await _halt();
    await _statuses.close();
  }

  // Scheduling

  void _schedule(Duration delay) {
    if (_disposed || _released || !_enabled) return;
    if (_pass != null) {
      _again = true;
      return;
    }
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(syncNow()));
  }

  Future<void> _halt() async {
    _stop = true;
    _again = false;
    _timer?.cancel();
    try {
      await _pass;
    } on Object {
      // The pass reports its own failures.
    }
    _timer?.cancel();
    await _closeBundle();
  }

  Future<void> _run() async {
    try {
      do {
        _again = false;
        if (!await isEnabled()) return _emit(SyncPhase.off);
        if (await _setting(syncPausedSettingKey) == '1') {
          return _emit(SyncPhase.paused);
        }
        if (await _credentials.readCredentials() == null) {
          return _emit(SyncPhase.notConnected);
        }
        if (!await _canRun()) {
          await _emit(SyncPhase.waiting);
          _retryAfter(retryDelay);
          return;
        }
        await _syncOnce();
        _failures = 0;
      } while (_again && !_stop);
      if (!_stop) await _emit(SyncPhase.upToDate);
    } on _SyncStopped {
      // The caller that stopped the pass sets the next status.
    } on SyncConflictException {
      await _emitQuietly(
        SyncPhase.needsAttention,
        problem: SyncProblem.changedElsewhere,
      );
    } on _SyncBlocked {
      await _emitQuietly(SyncPhase.waiting);
      _retryAfter(retryDelay);
    } on FloodWaitException catch (error) {
      await _emitQuietly(SyncPhase.waiting);
      _retryAfter(Duration(seconds: error.waitSeconds + 1));
    } on Object {
      if (_stop || _disposed) return;
      _failures++;
      final connected = _bundle != null;
      // A dropped connection needs a fresh Telegram session to recover.
      await _closeBundle();
      if (_failures < _failuresBeforeAttention) {
        await _emitQuietly(SyncPhase.waiting);
      } else {
        await _emitQuietly(
          SyncPhase.needsAttention,
          problem: connected ? SyncProblem.upload : SyncProblem.connection,
        );
      }
      final factor = 1 << (_failures - 1).clamp(0, 5);
      final delay = retryDelay * factor;
      _retryAfter(delay > _maxRetryDelay ? _maxRetryDelay : delay);
    }
  }

  /// Unlike [_schedule], called while the failed pass is still finishing.
  void _retryAfter(Duration delay) {
    if (_stop || _disposed) return;
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(syncNow()));
  }

  Future<void> _emitQuietly(SyncPhase phase, {SyncProblem? problem}) async {
    try {
      await _emit(phase, problem: problem);
    } on Object {
      // The database is closing with the vault.
    }
  }

  Future<void> _emit(
    SyncPhase phase, {
    int done = 0,
    int total = 0,
    SyncProblem? problem,
  }) async {
    final saved = int.tryParse(await _setting(syncLastSuccessSettingKey) ?? '');
    if (_disposed) return;
    _status = SyncStatus(
      phase,
      done: done,
      total: total,
      problem: problem,
      lastSuccess:
          saved == null ? null : DateTime.fromMillisecondsSinceEpoch(saved),
    );
    _statuses.add(_status);
  }

  // One pass

  Future<void> _syncOnce() async {
    final local = await readVaultSnapshot(_db);
    final rows = {for (final row in await _rows()) row.localFileId: row};
    final needed = <String, _LocalPart>{};
    for (final entry in local.versions) {
      for (final part in entry.parts) {
        needed.putIfAbsent(
          part.remoteFileId,
          () => _LocalPart(
            part: part,
            uploadId: uploadIdForVersionId(entry.version.id),
            partCount: entry.parts.length,
          ),
        );
      }
    }
    final missing = [
      for (final entry in needed.entries)
        if (rows[entry.key]?.uploaded != true) entry.key,
    ];
    final stale = [
      for (final row in rows.values)
        if (!needed.containsKey(row.localFileId)) row,
    ];
    if (missing.isEmpty && stale.isEmpty) {
      final items = await _itemsOf(_remapped(local, rows));
      if ((await _history()).digest == snapshotItemsDigest(items)) return;
    }

    await _emit(SyncPhase.syncing, total: missing.length);
    final chatId = await _ensureChannel();
    final gateway = _bundle!.gateway;
    final metadata = _tracked(_bundle!.buildMetadata(chatId));
    // Before uploading, so a conflict costs nothing.
    await _checkOwnHistory(metadata);
    for (final (index, id) in missing.indexed) {
      await _checkMayContinue();
      final row = await _uploadPart(gateway, chatId, needed[id]!, rows[id]);
      if (row == null) {
        // Permanently deleted while waiting its turn. Start from fresh rows.
        _again = true;
        return;
      }
      rows[id] = row;
      await _emit(
        SyncPhase.syncing,
        done: index + 1,
        total: missing.length,
      );
    }
    await _checkMayContinue();
    await _publish(metadata, _remapped(local, rows));
    await _deleteParts(gateway, stale);
  }

  Future<String> _ensureChannel() async {
    final saved = await _setting(syncChatIdSettingKey);
    final bundle = await _open(saved);
    if (bundle == null) {
      throw const GatewayFailure('telegram is not connected');
    }
    if (saved != null) return saved;
    final created = (await bundle.gateway.createVaultChannel()).trim();
    if (created.isEmpty) {
      throw const GatewayFailure('created channel has no chat id');
    }
    // Saved before anything is sent, so a retry reuses this channel.
    await _db.setSetting(syncChatIdSettingKey, created);
    return created;
  }

  Future<SyncPartRow?> _uploadPart(
    TelegramGateway gateway,
    String chatId,
    _LocalPart local,
    SyncPartRow? previous,
  ) async {
    final part = local.part;
    final uploadId = previous?.uploadId ?? local.uploadId;
    final partNumber = previous?.partNumber ?? part.partNumber;
    final partCount = previous?.partCount ?? local.partCount;
    PartRef? sent;
    if (previous != null) {
      sent = await _findSent(gateway, uploadId, partNumber);
    } else {
      await _db.into(_db.syncParts).insertOnConflictUpdate(
            SyncPartsCompanion.insert(
              localFileId: part.remoteFileId,
              uploadId: uploadId,
              partNumber: partNumber,
              partCount: partCount,
            ),
          );
    }
    if (sent == null) {
      final List<int> bytes;
      try {
        bytes = await _local.downloadRange(part.remoteFileId, 0, part.size);
        if (bytes.length != part.size) {
          throw GatewayFailure('local part ${part.partNumber} was incomplete');
        }
      } on Object {
        if (!await _isReferenced(part.remoteFileId)) return null;
        rethrow;
      }
      sent = await gateway.sendPart(uploadId, partNumber, partCount, bytes);
    }
    final row = SyncPartRow(
      localFileId: part.remoteFileId,
      uploadId: uploadId,
      partNumber: partNumber,
      partCount: partCount,
      uploaded: true,
      chatId: chatId,
      messageId: sent.messageId,
      remoteFileId: sent.remoteFileId,
      remoteUniqueId: sent.remoteUniqueId,
    );
    await _db.into(_db.syncParts).insertOnConflictUpdate(row);
    await _saveHistory((await _history()).copyWith(partsAdded: 1));
    return row;
  }

  Future<PartRef?> _findSent(
    TelegramGateway gateway,
    String uploadId,
    int partNumber,
  ) async {
    for (final ref in await gateway.listPartRefs(uploadId)) {
      if (ref.partNumber == partNumber) return ref;
    }
    return null;
  }

  Future<bool> _isReferenced(String localFileId) async {
    final row = await (_db.select(_db.parts)
          ..where((part) => part.remoteFileId.equals(localFileId))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> _publish(
    TrackedMetadataGateway metadata,
    VaultSnapshot snapshot,
  ) async {
    final items = await _itemsOf(snapshot);
    final digest = snapshotItemsDigest(items);
    var history = await _history();
    if (digest != history.digest) {
      // Again, because uploading may have taken hours.
      history = await _checkOwnHistory(metadata);
    }
    if (digest != history.digest) {
      // Recognizes the message if the reply to posting it is lost.
      history = history.copyWith(posting: digest);
      await _saveHistory(history);
      final recorder = _RecordingGateway(metadata);
      final sync = _metadataSync(recorder);
      final published = await _publishedItems();
      final full = history.ids.isEmpty ||
          history.changes >= listLimits.changeMessages ||
          history.parts >= listLimits.uploadedParts ||
          !await sync.appendChanges(
            snapshotChanges(snapshot, items: items, published: published),
            maxBytes: listLimits.changeBytes,
          );
      if (full) await sync.saveSnapshot(snapshot);
      history = full
          ? _History(
              ids: recorder.ids,
              old: [...history.old, ...history.ids],
              digest: digest,
            )
          : history.copyWith(
              ids: [...history.ids, ...recorder.ids],
              changes: history.changes + 1,
              digest: digest,
            );
      await _saveItems(items, published, history);
    }
    if (history.old.isNotEmpty) {
      try {
        await metadata.deleteMessages(history.old);
        await _saveHistory(history.copyWith(old: const []));
      } on Object {
        // Replaced messages are harmless. The next publish retries.
      }
    }
    await _db.setSetting(
      syncLastSuccessSettingKey,
      '${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// Makes sure nobody else wrote to the channel, and returns what is there.
  ///
  /// Normally this only sees that our newest message is still the newest one.
  /// Otherwise the history is downloaded: an op, or a file list this engine
  /// did not post, means another device restored this vault and changed it.
  Future<_History> _checkOwnHistory(TrackedMetadataGateway metadata) async {
    final known = await _history();
    if (known.ids.isNotEmpty) {
      final recent = await metadata.messageIdsFrom(known.ids.last);
      if (recent.length == 1 && recent.single == known.ids.last) return known;
    }
    final stored = await metadata.messageIdsFrom(null);
    final ours = {...known.ids, ...known.old};
    if (stored.every(ours.contains)) {
      // New channel, or some of our messages were deleted by hand. Start over
      // with a full list, which then replaces what is left.
      return _adopt(_History(old: stored, parts: known.parts), const {});
    }
    final found = await _metadataSync(metadata).loadSummary();
    if (found.ops.isNotEmpty) throw const SyncConflictException();
    final latest = found.latestSnapshot;
    if (latest == null) {
      // A full list whose upload was cut off.
      return _adopt(_History(old: stored, parts: known.parts), const {});
    }
    final items = await _itemsOf(latest);
    final digest = snapshotItemsDigest(items);
    if (digest != known.digest &&
        digest != known.posting &&
        snapshotDigest(latest) != await _setting(_legacyDigestSettingKey)) {
      throw const SyncConflictException();
    }
    return _adopt(
      _History(
        ids: stored,
        digest: digest,
        changes: stored.length,
        parts: known.parts,
      ),
      items,
    );
  }

  Future<_History> _adopt(_History history, Map<String, String> items) async {
    await _saveItems(items, await _publishedItems(), history);
    return history;
  }

  Future<_History> _history() async =>
      _History.parse(await _setting(syncHistorySettingKey));

  Future<void> _saveHistory(_History history) =>
      _db.setSetting(syncHistorySettingKey, history.encode());

  Future<Map<String, String>> _publishedItems() async => {
        for (final row in await _db.select(_db.syncItems).get())
          row.itemKey: row.digest,
      };

  /// Saves [items] and [history] together, so neither describes a different
  /// backup than the other.
  Future<void> _saveItems(
    Map<String, String> items,
    Map<String, String> previous,
    _History history,
  ) =>
      _db.transaction(() async {
        await _db.batch((batch) {
          for (final key in previous.keys) {
            if (items.containsKey(key)) continue;
            batch.deleteWhere(
              _db.syncItems,
              (row) => row.itemKey.equals(key),
            );
          }
          batch.insertAllOnConflictUpdate(_db.syncItems, [
            for (final MapEntry(:key, :value) in items.entries)
              if (previous[key] != value)
                SyncItemsCompanion.insert(itemKey: key, digest: value),
          ]);
        });
        await _saveHistory(history);
      });

  Future<void> _deleteParts(
    TelegramGateway gateway,
    List<SyncPartRow> rows,
  ) async {
    for (final row in rows) {
      final PartRef? ref;
      if (row.uploaded) {
        ref = PartRef(
          versionId: '',
          partNumber: row.partNumber,
          chatId: row.chatId,
          messageId: row.messageId,
          remoteFileId: row.remoteFileId,
          remoteUniqueId: row.remoteUniqueId,
          offset: 0,
          size: 0,
          blockCount: 0,
        );
      } else {
        ref = await _findSent(gateway, row.uploadId, row.partNumber);
      }
      if (ref != null && gateway is PartDeletionGateway) {
        await (gateway as PartDeletionGateway).deletePartRefs([ref]);
      }
      await (_db.delete(_db.syncParts)
            ..where((part) => part.localFileId.equals(row.localFileId)))
          .go();
    }
  }

  Future<void> _checkMayContinue() async {
    if (_stop) throw const _SyncStopped();
    if (!await _canRun()) throw const _SyncBlocked();
  }

  // Helpers

  TrackedMetadataGateway _tracked(MetadataGateway gateway) =>
      gateway is TrackedMetadataGateway
          ? gateway
          : throw StateError('sync needs message ids from its gateway');

  Future<TelegramGatewayBundle?> _open(String? chatId) async {
    final existing = _bundle;
    if (existing != null) return existing;
    final credentials = await _credentials.readCredentials();
    if (credentials == null) return null;
    final bundle = await _opener(
      support: _support,
      session: _session,
      root: _privateRoot,
      credentials: credentials,
      chatId: chatId,
    );
    final limiter = bundle.rateLimiter;
    if (limiter != null) {
      limiter.attachPersistence(
        load: () async => int.tryParse(
          await _db.getSetting(telegramFloodWaitSettingKey) ?? '',
        ),
        save: (epochMs) => _db.setSetting(
          telegramFloodWaitSettingKey,
          epochMs?.toString() ?? '',
        ),
      );
      await limiter.restorePersistedCooldown();
    }
    return _bundle = bundle;
  }

  Future<void> _closeBundle() async {
    final bundle = _bundle;
    _bundle = null;
    try {
      await bundle?.onClose?.call();
    } on Object {
      // Nothing left to release.
    }
  }

  MetadataSync _metadataSync(MetadataGateway gateway) => MetadataSync(
        gateway: gateway,
        metadataKey: _session.metadataKey,
        snapshotKey: _session.snapshotKey,
        vaultId: _session.vaultId,
      );

  Future<List<SyncPartRow>> _rows() => _db.select(_db.syncParts).get();

  Future<String?> _setting(String key) async {
    final value = await _db.getSetting(key);
    return value == null || value.isEmpty ? null : value;
  }

  /// [local] with every part pointing at its Telegram copy.
  VaultSnapshot _remapped(VaultSnapshot local, Map<String, SyncPartRow> rows) =>
      VaultSnapshot(
        nodes: local.nodes,
        bundles: local.bundles,
        entries: local.entries,
        opCount: 0,
        versions: [
          for (final entry in local.versions)
            VersionWithParts(
              version: entry.version,
              parts: [
                for (final part in entry.parts)
                  _remotePart(part, rows[part.remoteFileId]!),
              ],
            ),
        ],
      );

  PartRef _remotePart(PartRef part, SyncPartRow row) => PartRef(
        versionId: part.versionId,
        partNumber: part.partNumber,
        chatId: row.chatId,
        messageId: row.messageId,
        remoteFileId: row.remoteFileId,
        remoteUniqueId: row.remoteUniqueId,
        offset: part.offset,
        size: part.size,
        blockCount: part.blockCount,
      );
}

class _LocalPart {
  const _LocalPart({
    required this.part,
    required this.uploadId,
    required this.partCount,
  });

  final PartRef part;
  final String uploadId;
  final int partCount;
}

/// Hashing every item of a large vault would stall the window.
Future<Map<String, String>> _itemsOf(VaultSnapshot snapshot) async =>
    runsWorkInBackground
        ? Isolate.run(() => snapshotItems(snapshot))
        : snapshotItems(snapshot);

/// Points sync at a channel whose files and history already match [db], so
/// turning it on uploads no files again. The first sync posts a full list and
/// then removes [messageIds], the history it replaces.
Future<void> seedSyncFromChannel(
  OrbitDatabase db, {
  required String chatId,
  required List<String> messageIds,
}) async {
  await db.delete(db.syncItems).go();
  await db.setSetting(syncEnabledSettingKey, '1');
  await db.setSetting(syncPausedSettingKey, '0');
  await db.setSetting(syncChatIdSettingKey, chatId);
  await db.setSetting(
    syncHistorySettingKey,
    _History(old: messageIds).encode(),
  );
  await db.setSetting(
    syncLastSuccessSettingKey,
    '${DateTime.now().millisecondsSinceEpoch}',
  );
}

/// The messages this engine has in the channel and what they add up to.
class _History {
  const _History({
    this.ids = const [],
    this.old = const [],
    this.changes = 0,
    this.parts = 0,
    this.digest,
    this.posting,
  });

  factory _History.parse(String? raw) {
    if (raw == null) return const _History();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return _History(
      ids: (json['ids'] as List).cast<String>(),
      old: (json['old'] as List).cast<String>(),
      changes: json['changes'] as int,
      parts: json['parts'] as int,
      digest: json['digest'] as String?,
      posting: json['posting'] as String?,
    );
  }

  /// The full list and the changes after it, oldest first.
  final List<String> ids;

  /// Replaced messages that still have to be deleted.
  final List<String> old;

  /// Change messages and uploaded parts since the full list.
  final int changes;
  final int parts;

  /// [snapshotItemsDigest] of the published state, and of the one being
  /// posted.
  final String? digest;
  final String? posting;

  _History copyWith({
    List<String>? ids,
    List<String>? old,
    int? changes,
    int partsAdded = 0,
    String? digest,
    String? posting,
  }) =>
      _History(
        ids: ids ?? this.ids,
        old: old ?? this.old,
        changes: changes ?? this.changes,
        parts: parts + partsAdded,
        digest: digest ?? this.digest,
        posting: posting ?? this.posting,
      );

  String encode() => jsonEncode({
        'ids': ids,
        'old': old,
        'changes': changes,
        'parts': parts,
        'digest': digest,
        'posting': posting,
      });
}

/// Remembers the ids of the messages posted through it.
class _RecordingGateway implements MetadataGateway {
  _RecordingGateway(this._inner);

  final TrackedMetadataGateway _inner;
  final List<String> ids = [];

  @override
  Future<void> postMessage(List<int> bytes) async =>
      ids.add(await _inner.postTracked(bytes));

  @override
  Future<List<Uint8List>> loadMessages() => _inner.loadMessages();
}
