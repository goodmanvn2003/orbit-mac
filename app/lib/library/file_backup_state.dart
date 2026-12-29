import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../main.dart';
import '../telegram_gateway/local_gateway.dart';
import '../vault/metadata_sync.dart';
import '../vault/vault_environment.dart';
import '../vault/vault_service.dart';

/// Where the current version of a file is stored.
enum FileBackupState { onTelegram, waiting, localOnly }

/// Follows one file until its upload finishes. Null for folders.
final fileBackupStateProvider =
    StreamProvider.autoDispose.family<FileBackupState?, String>(
  (ref, nodeId) async* {
    final db = ref.watch(databaseProvider);
    final synced = ref.watch(telegramGatewayProvider) is LocalGateway;

    Future<FileBackupState?> read() async {
      final current = await db.currentVersionWithParts(nodeId);
      if (current == null) return null;
      if (!synced) {
        return isPendingUploadParts(current.parts)
            ? FileBackupState.waiting
            : FileBackupState.onTelegram;
      }
      // Sync lists a version only after all of its parts are uploaded.
      final key = syncItemKeyForVersion(current.version.id);
      final published = await (db.select(db.syncItems)
            ..where((row) => row.itemKey.equals(key)))
          .getSingleOrNull();
      if (published != null) return FileBackupState.onTelegram;
      return await db.getSetting(syncEnabledSettingKey) == '1'
          ? FileBackupState.waiting
          : FileBackupState.localOnly;
    }

    yield await read();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onAllTables([db.fileVersions, db.parts, db.syncItems]),
    )) {
      yield await read();
    }
  },
);
