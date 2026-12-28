import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/telegram_gateway/fake_gateway.dart';
import 'package:orbit/vault/metadata_sync.dart';
import 'package:orbit/vault/recovery_phrase.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/telegram_sync.dart';
import 'package:orbit/vault/vault_environment.dart';
import 'package:orbit/vault/vault_service.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'sqlcipher_host.dart';

/// A Telegram that keeps every message sent, so a part sent twice shows up.
class _Telegram extends FakeGateway {
  var channels = 0;
  final sends = <String>[];

  /// Accepts the next part, then loses the reply, as a dropped connection or
  /// a quit does.
  var loseNextReply = false;

  @override
  Future<String> createVaultChannel() {
    channels++;
    return super.createVaultChannel();
  }

  @override
  Future<PartRef> sendPart(
    String uploadId,
    int partNumber,
    int partCount,
    List<int> bytes,
  ) async {
    final ref = await super.sendPart(uploadId, partNumber, partCount, bytes);
    sends.add('$uploadId/$partNumber');
    if (loseNextReply) {
      loseNextReply = false;
      throw const GatewayFailure('connection lost');
    }
    return ref;
  }
}

/// A channel history that counts downloads and can lose a reply.
class _History extends InMemoryMetadataGateway {
  var downloads = 0;
  var loseNextReply = false;
  final sizes = <int>[];

  @override
  Future<String> postTracked(List<int> bytes) async {
    final id = await super.postTracked(bytes);
    sizes.add(bytes.length);
    if (loseNextReply) {
      loseNextReply = false;
      throw const GatewayFailure('connection lost');
    }
    return id;
  }

  @override
  Future<List<Uint8List>> loadMessages() {
    downloads++;
    return super.loadMessages();
  }
}

class _Fixture {
  _Fixture._(this.support, this.session, this.environment, this.seed);

  static Future<_Fixture> open({int seed = 17}) async {
    final support = Directory.systemTemp.createTempSync('orbit-sync-');
    addTearDown(() {
      if (support.existsSync()) support.deleteSync(recursive: true);
    });
    final session =
        VaultSession.fromMasterKey(generateMasterKey(random: Random(seed)));
    final environment =
        await VaultEnvironment.open(support: support, session: session);
    final fixture = _Fixture._(support, session, environment, seed);
    addTearDown(environment.close);
    await fixture.credentials.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      backend: vaultBackendLocal,
    );
    fixture.engine = fixture.newEngine();
    addTearDown(() => fixture.engine.dispose());
    return fixture;
  }

  final Directory support;
  final VaultSession session;
  final VaultEnvironment environment;
  final int seed;
  final credentials = InMemoryTelegramCredentialStore();
  final telegram = _Telegram();
  final metadata = _History();
  var limits = const SyncListLimits();
  var opens = 0;
  var tick = 0;
  var allowed = true;
  late TelegramSyncEngine engine;

  late final vault = _vaultFor(environment, support);

  VaultService _vaultFor(VaultEnvironment env, Directory directory) =>
      VaultService(
        db: env.db,
        gateway: env.gateway,
        metadataGateway: env.metadata,
        session: env.session,
        clockFactory: () => HybridClock(
          physicalMillis: 1700000000000 + ++tick,
          counter: 0,
          deviceId: 'sync-test',
        ),
        appDirectory: directory,
        vaultRoot: env.root,
      );

  Future<TelegramGatewayBundle> openTelegram({
    required Directory support,
    required VaultSession session,
    required Directory root,
    required TelegramAppCredentials credentials,
    required String? chatId,
  }) async {
    opens++;
    return TelegramGatewayBundle(
      gateway: telegram,
      buildMetadata: (_) => metadata,
    );
  }

  MetadataSync get history => MetadataSync(
        gateway: metadata,
        metadataKey: session.metadataKey,
        snapshotKey: session.snapshotKey,
        vaultId: session.vaultId,
      );

  TelegramSyncEngine newEngine() => TelegramSyncEngine(
        db: environment.db,
        session: session,
        localGateway: environment.gateway,
        credentialStore: credentials,
        opener: openTelegram,
        support: support,
        privateRoot: support,
        canRun: () async => allowed,
        // Tests start passes themselves.
        debounce: const Duration(hours: 1),
        retryDelay: const Duration(hours: 1),
        listLimits: limits,
      );

  /// Restores from the phrase and Telegram on an empty install.
  Future<Map<String, Uint8List>> restoredFiles() async {
    final directory = Directory.systemTemp.createTempSync('orbit-restored-');
    final store = InMemoryTelegramCredentialStore();
    await store.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      chatId: telegram.chatId,
      backend: vaultBackendTelegram,
    );
    final env = await VaultEnvironment.open(
      support: directory,
      session:
          VaultSession.fromMasterKey(generateMasterKey(random: Random(seed))),
      credentialStore: store,
      telegramEnvironmentOpener: openTelegram,
      intent: VaultOpenIntent.restoreFromPhrase,
    );
    try {
      final service = _vaultFor(env, directory);
      return {
        for (final node in await env.db.allNodes())
          if (node.kind == NodeKind.fileNode && !node.isDeleted)
            node.name: await service.readFileBytes(node.id),
      };
    } finally {
      await env.close();
      directory.deleteSync(recursive: true);
    }
  }
}

Uint8List _bytes(int length, int seed) => Uint8List.fromList(
      [for (var i = 0; i < length; i++) (i * 31 + seed) & 0xff],
    );

void main() {
  ensureHostSqlCipherForTests();
  final skip = hostSqlCipherSkipReason;

  test('a vault with sync off never contacts Telegram', () async {
    final f = await _Fixture.open();
    await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.start();
    expect(f.engine.status.phase, SyncPhase.off);
    expect(f.opens, 0);
    expect(f.telegram.channels, 0);
  }, skip: skip);

  test('sync waits for a sign-in and then restores everything', () async {
    final f = await _Fixture.open();
    final a = _bytes(1800, 3);
    final b = _bytes(700, 5);
    final c = _bytes(600, 9);
    final id = await f.vault.importFile(null, 'a.bin', a);
    await f.vault.duplicate(id);
    await f.vault.importFilesBundled([
      (parentId: null, name: 'b.txt', bytes: b),
      (parentId: null, name: 'c.txt', bytes: c),
    ]);
    await f.credentials.clear();
    await f.engine.setEnabled(true);
    expect(f.engine.status.phase, SyncPhase.notConnected);
    expect(f.telegram.sends, isEmpty);

    await f.credentials.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      backend: vaultBackendLocal,
    );
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(f.engine.status.lastSuccess, isNotNull);
    // The copy shares its original's part, and the bundle is one part.
    expect(f.telegram.sends, hasLength(2));
    final restored = await f.restoredFiles();
    expect(restored['a.bin'], a);
    expect(restored['b.txt'], b);
    expect(restored['c.txt'], c);
    expect(restored, hasLength(4));
    // The Mac still reads its own copy.
    expect(await f.vault.readFileBytes(id), a);
  }, skip: skip);

  test('later changes upload once and an unchanged vault posts nothing',
      () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    final messages = (await f.metadata.loadMessages()).single;
    await f.engine.syncNow();
    expect((await f.metadata.loadMessages()).single, messages);

    await f.vault.rename(id, 'renamed.bin');
    await f.vault.importFile(null, 'b.bin', _bytes(800, 2));
    await f.engine.syncNow();
    expect(f.telegram.sends, hasLength(2));
    expect((await f.restoredFiles()).keys, {'renamed.bin', 'b.bin'});
  }, skip: skip);

  test('an interrupted upload resumes without duplicates or a new channel',
      () async {
    final f = await _Fixture.open();
    await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.vault.importFile(null, 'b.bin', _bytes(900, 2));
    f.telegram.loseNextReply = true;
    await f.engine.setEnabled(true);
    expect(f.engine.status.phase, SyncPhase.waiting);
    expect(f.engine.status.lastSuccess, isNull);
    // Nothing points at half a backup.
    expect(await f.metadata.loadMessages(), isEmpty);

    // A new engine on the same database is what a restarted app has.
    await f.engine.dispose();
    f.engine = f.newEngine();
    await f.engine.start();
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(f.telegram.sends.toSet(), hasLength(2));
    expect(f.telegram.sends, hasLength(2));
    expect(f.telegram.channels, 1);
    expect(await f.restoredFiles(), hasLength(2));
  }, skip: skip);

  test('only a permanent delete removes the Telegram copy', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.vault.importFile(null, 'b.bin', _bytes(900, 2));
    await f.engine.setEnabled(true);

    await f.vault.delete(id);
    await f.engine.syncNow();
    expect(f.telegram.deletedRefs, isEmpty);
    expect((await f.restoredFiles()).keys, {'b.bin'});

    await f.vault.purge(id);
    await f.engine.syncNow();
    expect(f.telegram.deletedRefs, hasLength(1));
    expect(f.telegram.storedPartCount, 1);
    expect((await f.restoredFiles()).keys, {'b.bin'});
  }, skip: skip);

  test('stops instead of hiding changes made on another device', () async {
    final f = await _Fixture.open();
    await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    await f.history.appendOp(
      const OrbitOp(
        id: 'other',
        clock: HybridClock(
          physicalMillis: 1800000000000,
          counter: 0,
          deviceId: 'phone',
        ),
        deviceId: 'phone',
        kind: OpKind.createFolder,
        nodeId: 'phone-folder',
        name: 'From phone',
      ),
    );
    await f.vault.importFile(null, 'b.bin', _bytes(900, 2));
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.needsAttention);
    expect(f.engine.status.problem, SyncProblem.changedElsewhere);
    expect(f.telegram.sends, hasLength(1));
    expect(await f.metadata.loadMessages(), hasLength(2));
    // Removing the copy would delete that device's changes too.
    await f.engine.setEnabled(false);
    await expectLater(
      f.engine.deleteRemoteCopy(),
      throwsA(isA<SyncConflictException>()),
    );
    expect(f.telegram.storedPartCount, 1);
  }, skip: skip);

  test('waits for backup rules, rate limits, and while paused', () async {
    final f = await _Fixture.open();
    await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    f.allowed = false;
    await f.engine.setEnabled(true);
    expect(f.engine.status.phase, SyncPhase.waiting);
    expect(f.opens, 0);

    f.allowed = true;
    f.telegram.floodNextSend = true;
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.waiting);

    await f.engine.setPaused(true);
    expect(f.engine.status.phase, SyncPhase.paused);
    expect(f.telegram.sends, isEmpty);
    await f.engine.setPaused(false);
    expect(f.engine.status.phase, SyncPhase.upToDate);
  }, skip: skip);

  test('repeated failures ask for attention', () async {
    final f = await _Fixture.open();
    await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    f.telegram.failAfterSends = 0;
    await f.engine.setEnabled(true);
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.waiting);
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.needsAttention);
    expect(f.engine.status.problem, SyncProblem.upload);
    f.telegram.failAfterSends = null;
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.upToDate);
  }, skip: skip);

  test('turning sync off keeps the copy unless it is deleted', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    await f.engine.setEnabled(false);
    expect(f.engine.status.phase, SyncPhase.off);
    expect(f.telegram.storedPartCount, 1);

    await f.engine.deleteRemoteCopy();
    expect(f.telegram.storedPartCount, 0);
    expect(await f.metadata.loadMessages(), isEmpty);
    expect(await f.vault.readFileBytes(id), _bytes(900, 1));

    await f.engine.setEnabled(true);
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(await f.restoredFiles(), hasLength(1));
  }, skip: skip);

  test('a small change sends a small message and downloads nothing', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.environment.db.saveNodes([
      for (var i = 0; i < 3000; i++)
        OrbitNode(
          id: 'folder-$i',
          parentId: null,
          name: 'Folder number $i',
          kind: NodeKind.folder,
          createdClock: HybridClock(
            physicalMillis: 1600000000000 + i,
            counter: 0,
            deviceId: 'sync-test',
          ),
          updatedClock: HybridClock(
            physicalMillis: 1600000000000 + i,
            counter: 0,
            deviceId: 'sync-test',
          ),
        ),
    ]);
    await f.engine.setEnabled(true);
    final fullList = f.metadata.sizes.single;
    final downloads = f.metadata.downloads;

    await f.vault.rename(id, 'renamed.bin');
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(f.metadata.sizes, hasLength(2));
    expect(f.metadata.sizes.last, lessThan(1024));
    expect(fullList, greaterThan(20 * 1024));
    expect(f.metadata.downloads, downloads);
    expect((await f.restoredFiles()).keys, {'renamed.bin'});
  }, skip: skip);

  test('many kinds of change restore from the list plus its changes', () async {
    final f = await _Fixture.open();
    final a = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    final gone = await f.vault.importFile(null, 'gone.bin', _bytes(900, 2));
    await f.engine.setEnabled(true);

    final folder = await f.vault.createFolder(null, 'Folder');
    await f.vault.move(a, folder);
    await f.engine.syncNow();
    await f.vault.importFilesBundled([
      (parentId: folder, name: 'b.txt', bytes: _bytes(700, 5)),
      (parentId: folder, name: 'c.txt', bytes: _bytes(600, 9)),
    ]);
    await f.engine.syncNow();
    await f.vault.delete(gone);
    await f.vault.purge(gone);
    await f.engine.syncNow();
    // One full list, then one message for each sync.
    expect(f.metadata.messageCount, 4);

    final restored = await f.restoredFiles();
    expect(restored.keys.toSet(), {'a.bin', 'b.txt', 'c.txt'});
    expect(restored['a.bin'], _bytes(900, 1));
    expect(restored['b.txt'], _bytes(700, 5));
    expect(restored['c.txt'], _bytes(600, 9));
  }, skip: skip);

  test('the full list is renewed before it gets too old', () async {
    for (final limits in const [
      SyncListLimits(changeMessages: 2),
      SyncListLimits(uploadedParts: 2),
      SyncListLimits(changeBytes: 10),
    ]) {
      final f = await _Fixture.open();
      f.limits = limits;
      await f.engine.dispose();
      f.engine = f.newEngine();
      await f.engine.setEnabled(true);
      for (var i = 0; i < 6; i++) {
        await f.vault.importFile(null, '$i.bin', _bytes(900, i));
        await f.engine.syncNow();
        // Replaced messages are removed, so the channel does not grow.
        expect(f.metadata.messageCount, lessThanOrEqualTo(3));
      }
      expect(f.metadata.sizes, hasLength(7));
      expect(await f.restoredFiles(), hasLength(6));
    }
  }, skip: skip);

  test('a lost reply to a change is recognized as our own', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    f.metadata.loseNextReply = true;
    await f.engine.setEnabled(true);
    expect(f.engine.status.phase, SyncPhase.waiting);
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.upToDate);

    await f.vault.rename(id, 'b.bin');
    f.metadata.loseNextReply = true;
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.waiting);
    // Changed again before the retry.
    await f.vault.rename(id, 'c.bin');
    await f.engine.dispose();
    f.engine = f.newEngine();
    await f.engine.start();
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(f.metadata.messageCount, 3);
    expect((await f.restoredFiles()).keys, {'c.bin'});
  }, skip: skip);

  test('continues a backup made by the first build with sync', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    final latest = await f.history.loadLatestSnapshot();
    final db = f.environment.db;
    await db.setSetting('sync.published_digest_v1', snapshotDigest(latest!));
    await db.setSetting(syncHistorySettingKey, '');
    await db.delete(db.syncItems).go();

    await f.vault.rename(id, 'b.bin');
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(f.telegram.sends, hasLength(1));
    expect(f.metadata.messageCount, 2);
    expect((await f.restoredFiles()).keys, {'b.bin'});
  }, skip: skip);

  test('a newer full list from any device replaces older changes', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    await f.vault.rename(id, 'b.bin');
    await f.engine.syncNow();
    final merged = (await f.history.loadLatestSnapshot())!;
    expect(merged.nodes.single.name, 'b.bin');
    merged.nodes.single.name = 'c.bin';
    await f.history.saveSnapshot(merged);
    expect(await f.history.compact(), 2);
    expect(f.metadata.messageCount, 1);
    expect((await f.restoredFiles()).keys, {'c.bin'});
  }, skip: skip);

  test('deleting the full list by hand posts a new one', () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    await f.vault.rename(id, 'b.bin');
    await f.engine.syncNow();
    await f.metadata.deleteMessages(await f.metadata.messageIdsFrom(null));

    await f.vault.rename(id, 'c.bin');
    await f.engine.syncNow();
    expect(f.engine.status.phase, SyncPhase.upToDate);
    expect(f.metadata.messageCount, 1);
    expect((await f.restoredFiles()).keys, {'c.bin'});
  }, skip: skip);

  test('changes without their full list never restore as a whole vault',
      () async {
    final f = await _Fixture.open();
    final id = await f.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await f.engine.setEnabled(true);
    await f.vault.rename(id, 'b.bin');
    await f.engine.syncNow();
    final ids = await f.metadata.messageIdsFrom(null);
    await f.metadata.deleteMessages([ids.first]);
    await expectLater(
      f.history.loadSummary(),
      throwsA(isA<MissingSnapshotError>()),
    );
  }, skip: skip);

  test('older vaults gain sync tracking with sync off', () async {
    for (final from in [7, 8]) {
      final dir = Directory.systemTemp.createTempSync('orbit-v7-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/orbit.sqlite');
      final created = OrbitDatabase(NativeDatabase(file));
      await created.setSetting('probe', 'kept');
      await created.close();
      final raw = sqlite3.open(file.path);
      raw.execute('DROP TABLE sync_items');
      if (from < 8) raw.execute('DROP TABLE sync_parts');
      raw.execute('PRAGMA user_version = $from');
      raw.dispose();

      final migrated = OrbitDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      expect(await migrated.getSetting('probe'), 'kept');
      expect(await migrated.getSetting(syncEnabledSettingKey), isNull);
      await migrated.into(migrated.syncParts).insert(
            SyncPartsCompanion.insert(
              localFileId: 'local',
              uploadId: 'upload',
              partNumber: 0,
              partCount: 1,
            ),
          );
      expect(
        (await migrated.select(migrated.syncParts).getSingle()).uploaded,
        isFalse,
      );
      expect(await migrated.select(migrated.syncItems).get(), isEmpty);
    }
  }, skip: skip);
}
