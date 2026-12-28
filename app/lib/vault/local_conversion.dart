import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;

import '../core_crypto/block_crypto.dart';
import '../core_models/background_work.dart';
import '../core_models/models.dart';
import '../core_transfer/transfer.dart';
import '../db/database.dart';
import '../telegram_gateway/gateway.dart';
import '../telegram_gateway/local_gateway.dart';
import 'local_metadata_gateway.dart';
import 'metadata_sync.dart';
import 'secret_store.dart';
import 'telegram_migration.dart' show uploadIdForVersionId;
import 'telegram_sync.dart';
import 'vault_environment.dart';
import 'vault_service.dart';

enum LocalConversionProblem {
  /// Uploads are waiting, paused, or failed.
  unfinishedTransfers,

  /// Telegram's file list is not the one on this computer.
  changedElsewhere,
}

class LocalConversionException implements Exception {
  const LocalConversionException(this.problem);

  final LocalConversionProblem problem;
}

/// The user stopped the download. Asking again continues it.
class LocalConversionCancelled implements Exception {
  const LocalConversionCancelled();
}

/// Turns a Telegram-backed vault into a local one with sync on, reusing the
/// existing channel as its backup.
///
/// Every encrypted part is downloaded and authenticated first. Each one is
/// recorded in [SyncParts], so a stopped download continues where it was and
/// sync later knows that Telegram already has the part. Until the final
/// transaction the vault still works from Telegram. That transaction also sets
/// [mainCopyLocalSettingKey], which makes the next open use the local copy,
/// so a crash can never leave local file locations with a Telegram gateway.
///
/// Transfers must be frozen, and the vault has to be reopened afterwards.
Future<void> convertToLocalVault({
  required VaultSession session,
  required OrbitDatabase db,
  required Directory vaultRoot,
  required TelegramGateway telegram,
  required MetadataGateway telegramMetadata,
  required String chatId,
  void Function(int done, int total)? onProgress,
  bool Function()? isCancelled,
}) async {
  if (telegramMetadata is! TrackedMetadataGateway) {
    throw StateError('conversion needs message ids from its gateway');
  }
  void checkCancelled() {
    if (isCancelled?.call() ?? false) throw const LocalConversionCancelled();
  }

  final versions = await db.allVersionsWithParts();
  final chats = {
    for (final entry in versions)
      for (final part in entry.parts) part.chatId,
  };
  if ((await db.incompleteJobsNow()).isNotEmpty ||
      chats.contains(pendingUploadChatId)) {
    throw const LocalConversionException(
      LocalConversionProblem.unfinishedTransfers,
    );
  }
  if (chats.any((id) => id != chatId)) {
    throw const GatewayFailure('some files are in another channel');
  }
  // Checked before a long download, and again right before switching.
  await _checkTelegramMatches(session, db, telegramMetadata);
  checkCancelled();

  final needed = <String, ({VersionWithParts entry, PartRef part})>{
    for (final entry in versions)
      for (final part in entry.parts)
        part.remoteFileId: (entry: entry, part: part),
  };
  final local = await LocalGateway.open(vaultRoot);
  final saved = <String, SyncPartRow>{};
  for (final row in await db.select(db.syncParts).get()) {
    final part = needed[row.remoteFileId]?.part;
    if (part != null && await _hasPart(local, row.localFileId, part.size)) {
      saved[row.remoteFileId] = row;
      continue;
    }
    // Left by an earlier attempt, for a file deleted since.
    await local.deleteStoredParts([row.localFileId]);
    await (db.delete(db.syncParts)
          ..where((table) => table.localFileId.equals(row.localFileId)))
        .go();
  }
  onProgress?.call(saved.length, needed.length);
  for (final MapEntry(key: remoteFileId, value: (:entry, :part))
      in needed.entries) {
    if (saved.containsKey(remoteFileId)) continue;
    checkCancelled();
    final bytes = await _download(telegram, part, isCancelled);
    checkCancelled();
    await _verify(session, entry.version, part, bytes);
    final stored = await _store(local, part, bytes);
    final row = SyncPartRow(
      localFileId: stored.remoteFileId,
      uploadId: uploadIdForVersionId(entry.version.id),
      partNumber: part.partNumber,
      partCount: entry.parts.length,
      uploaded: true,
      chatId: part.chatId,
      messageId: part.messageId,
      remoteFileId: remoteFileId,
      remoteUniqueId: part.remoteUniqueId,
    );
    await db.into(db.syncParts).insertOnConflictUpdate(row);
    saved[remoteFileId] = row;
    onProgress?.call(saved.length, needed.length);
    if (telegram is DownloadCacheGateway) {
      await (telegram as DownloadCacheGateway).dropDownload(remoteFileId);
    }
  }
  for (final MapEntry(:key, :value) in saved.entries) {
    if (!await _hasPart(local, value.localFileId, needed[key]!.part.size)) {
      throw const GatewayFailure('a downloaded part is missing');
    }
  }
  checkCancelled();
  final messageIds = await _checkTelegramMatches(session, db, telegramMetadata);

  // Written first: without the switch below nothing reads it.
  final metadata = LocalMetadataGateway(vaultRoot);
  final replaced = [
    for (final message in await metadata.loadStoredMessages())
      if (message.id != null) message.id!,
  ];
  final snapshot = await readVaultSnapshot(db);
  await MetadataSync(
    gateway: metadata,
    metadataKey: session.metadataKey,
    snapshotKey: session.snapshotKey,
    vaultId: session.vaultId,
  ).saveSnapshot(_withLocalParts(snapshot, saved));
  await metadata.deleteMessages(replaced);

  await db.transaction(() async {
    final current = await db.allVersionsWithParts();
    if (current.any(
      (entry) => entry.parts.any((p) => !saved.containsKey(p.remoteFileId)),
    )) {
      throw const LocalConversionException(
        LocalConversionProblem.unfinishedTransfers,
      );
    }
    for (final MapEntry(:key, :value) in saved.entries) {
      await (db.update(db.parts)
            ..where((table) => table.remoteFileId.equals(key)))
          .write(
        PartsCompanion(
          chatId: const Value(localChatId),
          messageId: const Value(0),
          remoteFileId: Value(value.localFileId),
          remoteUniqueId: Value('local-${value.localFileId}'),
        ),
      );
    }
    await seedSyncFromChannel(db, chatId: chatId, messageIds: messageIds);
    await db.setSetting(mainCopyLocalSettingKey, '1');
  });
}

/// Fails unless restoring from Telegram would give exactly the vault on this
/// computer. Returns the ids of the messages that say so.
Future<List<String>> _checkTelegramMatches(
  VaultSession session,
  OrbitDatabase db,
  TrackedMetadataGateway metadata,
) async {
  final ids = await metadata.messageIdsFrom(null);
  final restored = OrbitDatabase.memory();
  try {
    await MetadataSync(
      gateway: metadata,
      metadataKey: session.metadataKey,
      snapshotKey: session.snapshotKey,
      vaultId: session.vaultId,
    ).restoreInto(restored);
    final theirs = snapshotItems(await readVaultSnapshot(restored));
    final ours = snapshotItems(await readVaultSnapshot(db));
    if (snapshotItemsDigest(theirs) != snapshotItemsDigest(ours)) {
      throw const LocalConversionException(
        LocalConversionProblem.changedElsewhere,
      );
    }
  } finally {
    await restored.close();
  }
  return ids;
}

Future<Uint8List> _download(
  TelegramGateway telegram,
  PartRef part,
  bool Function()? isCancelled,
) async {
  try {
    final bytes = telegram is StreamingDownloadGateway
        ? await (telegram as StreamingDownloadGateway).downloadRangeWithOptions(
            part.remoteFileId,
            0,
            part.size,
            options: DownloadRangeOptions(
              chatId: part.chatId,
              messageId: part.messageId,
              partSize: part.size,
              isCancelled: isCancelled,
            ),
          )
        : await telegram.downloadRange(part.remoteFileId, 0, part.size);
    if (bytes.length != part.size) {
      throw GatewayFailure('part ${part.partNumber} was incomplete');
    }
    return bytes;
  } on Object {
    if (isCancelled?.call() ?? false) throw const LocalConversionCancelled();
    rethrow;
  }
}

Future<PartRef> _store(
    LocalGateway local, PartRef part, List<int> bytes) async {
  final uploadId = 'telegram-${part.remoteFileId}';
  // A crash before the part was recorded leaves this, possibly unverified.
  await local.deletePartRefs(await local.listPartRefs(uploadId));
  return local.sendPart(uploadId, 1, 1, bytes);
}

Future<bool> _hasPart(LocalGateway local, String id, int size) async {
  try {
    await local.downloadRange(id, size, 0);
    return true;
  } on GatewayFailure {
    return false;
  }
}

Future<void> _verify(
  VaultSession session,
  FileVersion version,
  PartRef part,
  Uint8List bytes,
) async {
  final fileKey = unwrapFileKey(session.filewrapKey, version.wrappedFileKey);
  final blockSize = version.blockSize;
  final totalBlocks = version.totalBlocks;
  final fileSize = version.size;
  final firstBlock = (part.partNumber - 1) * version.partBlockCount;
  final blockCount = part.blockCount;
  final label = 'version ${version.id} part ${part.partNumber}';
  void verify() => verifyPartCipherBytes(
        cipherBytes: bytes,
        fileKey: fileKey,
        blockSize: blockSize,
        totalBlocks: totalBlocks,
        fileSize: fileSize,
        firstBlock: firstBlock,
        blockCount: blockCount,
        allBlocks: true,
        label: label,
      );
  runsWorkInBackground ? await Isolate.run(verify) : verify();
}

VaultSnapshot _withLocalParts(
  VaultSnapshot snapshot,
  Map<String, SyncPartRow> saved,
) =>
    VaultSnapshot(
      nodes: snapshot.nodes,
      bundles: snapshot.bundles,
      entries: snapshot.entries,
      opCount: 0,
      versions: [
        for (final entry in snapshot.versions)
          VersionWithParts(
            version: entry.version,
            parts: [
              for (final part in entry.parts)
                PartRef(
                  versionId: part.versionId,
                  partNumber: part.partNumber,
                  chatId: localChatId,
                  messageId: 0,
                  remoteFileId: saved[part.remoteFileId]!.localFileId,
                  remoteUniqueId:
                      'local-${saved[part.remoteFileId]!.localFileId}',
                  offset: part.offset,
                  size: part.size,
                  blockCount: part.blockCount,
                ),
            ],
          ),
      ],
    );
