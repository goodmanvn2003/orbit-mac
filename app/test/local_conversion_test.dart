import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/core_transfer/transfer.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/telegram_gateway/fake_gateway.dart';
import 'package:orbit/telegram_gateway/local_gateway.dart';
import 'package:orbit/vault/local_conversion.dart';
import 'package:orbit/vault/metadata_sync.dart';
import 'package:orbit/vault/recovery_phrase.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/telegram_sync.dart';
import 'package:orbit/vault/vault_environment.dart';
import 'package:orbit/vault/vault_service.dart';

import 'sqlcipher_host.dart';

class _Telegram extends FakeGateway {
  final sends = <String>[];
  final downloads = <String>[];
  var offline = false;
  String? damaged;

  @override
  Future<PartRef> sendPart(
    String uploadId,
    int partNumber,
    int partCount,
    List<int> bytes,
  ) {
    sends.add('$uploadId/$partNumber');
    return super.sendPart(uploadId, partNumber, partCount, bytes);
  }

  @override
  Future<Uint8List> downloadRange(String id, int offset, int limit) async {
    if (offline) throw const GatewayFailure('offline');
    downloads.add(id);
    final bytes = await super.downloadRange(id, offset, limit);
    if (id != damaged) return bytes;
    return Uint8List.fromList(bytes)..[bytes.length ~/ 2] ^= 1;
  }
}

Uint8List _bytes(int length, int seed) => Uint8List.fromList(
      [for (var i = 0; i < length; i++) (i * 31 + seed) & 0xff],
    );

/// A Telegram-backed vault holding every kind of file and change.
class _Fixture {
  _Fixture._(this.support);

  static Future<_Fixture> open() async {
    final support = Directory.systemTemp.createTempSync('orbit-keep-local-');
    addTearDown(() {
      if (support.existsSync()) support.deleteSync(recursive: true);
    });
    final f = _Fixture._(support);
    await f.credentials.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      backend: vaultBackendTelegram,
    );
    f.environment = await f._open(support, VaultOpenIntent.createNew);
    addTearDown(() => f.environment.close());
    await f._fill();
    return f;
  }

  final Directory support;
  final credentials = InMemoryTelegramCredentialStore();
  final telegram = _Telegram();
  final metadata = InMemoryMetadataGateway();
  final contents = <String, Uint8List>{};
  final session =
      VaultSession.fromMasterKey(generateMasterKey(random: Random(31)));
  late VaultEnvironment environment;
  var _tick = 0;

  OrbitDatabase get db => environment.db;
  VaultService get vault => vaultFor(environment, support);

  HybridClock _clock() => HybridClock(
        physicalMillis: 1700000000000 + ++_tick,
        counter: 0,
        deviceId: 'keep-local-test',
      );

  VaultService vaultFor(VaultEnvironment env, Directory directory) =>
      VaultService(
        db: env.db,
        gateway: env.gateway,
        metadataGateway: env.metadata,
        session: session,
        clockFactory: _clock,
        appDirectory: directory,
        vaultRoot: env.root,
      );

  Future<VaultEnvironment> _open(
    Directory directory,
    VaultOpenIntent intent, [
    TelegramCredentialStore? store,
  ]) =>
      VaultEnvironment.open(
        support: directory,
        session: session,
        credentialStore: store ?? credentials,
        telegramEnvironmentOpener: openTelegram,
        intent: intent,
      );

  Future<TelegramGatewayBundle> openTelegram({
    required Directory support,
    required VaultSession session,
    required Directory root,
    required TelegramAppCredentials credentials,
    required String? chatId,
  }) async =>
      TelegramGatewayBundle(
        gateway: telegram,
        buildMetadata: (_) => metadata,
      );

  Future<void> _fill() async {
    final folder = await vault.createFolder(null, 'Docs');
    final a = await vault.importFile(folder, 'a.bin', _bytes(1800, 3));
    final copy = await vault.duplicate(a);
    await vault.rename(copy, 'copy.bin');
    await vault.importFilesBundled([
      (parentId: folder, name: 'b.txt', bytes: _bytes(900, 5)),
      (parentId: null, name: 'c.txt', bytes: _bytes(700, 9)),
    ]);
    final big = await uploadFile(
      plaintext: _bytes(5000, 13),
      fileKey: generateMasterKey(random: Random(19)),
      wrappingKey: session.filewrapKey,
      dedupSecret: session.dedupKey,
      blockSize: 1024,
      partBlockCount: 2,
      uploadId: 'multipart-upload',
      nodeId: 'node-big-0123456789abcdef',
      gateway: telegram,
      clockFactory: _clock,
    );
    await vault.finalizeImport(
      parentId: null,
      name: 'big.bin',
      version: big.version,
      parts: big.parts,
      clock: _clock(),
    );
    final trashed = await vault.importFile(null, 'trash.bin', _bytes(400, 21));
    await vault.delete(trashed);
    final gone = await vault.importFile(null, 'gone.bin', _bytes(300, 23));
    await vault.delete(gone);
    await vault.purge(gone);
    // Importing reads parts back to check them.
    telegram.downloads.clear();
    contents.addAll({
      'a.bin': _bytes(1800, 3),
      'copy.bin': _bytes(1800, 3),
      'b.txt': _bytes(900, 5),
      'c.txt': _bytes(700, 9),
      'big.bin': _bytes(5000, 13),
      'trash.bin': _bytes(400, 21),
    });
  }

  Future<Set<String>> remoteIds() async => {
        for (final entry in await db.allVersionsWithParts())
          for (final part in entry.parts) part.remoteFileId,
      };

  Future<void> convert({
    void Function(int done, int total)? onProgress,
    bool Function()? isCancelled,
  }) =>
      convertToLocalVault(
        session: session,
        db: db,
        vaultRoot: environment.root,
        telegram: environment.gateway,
        telegramMetadata: environment.metadata,
        chatId: telegram.chatId,
        onProgress: onProgress,
        isCancelled: isCancelled,
      );

  Future<void> reopen() async {
    await environment.close();
    environment = await _open(support, VaultOpenIntent.reopen);
  }

  Future<Map<String, Uint8List>> files([
    VaultEnvironment? env,
    Directory? directory,
  ]) async {
    final from = env ?? environment;
    final service = vaultFor(from, directory ?? support);
    return {
      for (final node in await from.db.allNodes())
        if (node.kind == NodeKind.fileNode && node.name != 'gone.bin')
          node.name: await service.readFileBytes(node.id),
    };
  }

  TelegramSyncEngine newEngine() {
    final engine = TelegramSyncEngine(
      db: db,
      session: session,
      localGateway: environment.gateway,
      credentialStore: credentials,
      opener: openTelegram,
      support: support,
      privateRoot: support,
      debounce: const Duration(hours: 1),
      retryDelay: const Duration(hours: 1),
    );
    addTearDown(engine.dispose);
    return engine;
  }

  /// Restores from the phrase and Telegram on an empty install.
  Future<Map<String, Uint8List>> restored() async {
    final directory = Directory.systemTemp.createTempSync('orbit-restored-');
    final store = InMemoryTelegramCredentialStore();
    await store.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      chatId: telegram.chatId,
      backend: vaultBackendTelegram,
    );
    final env =
        await _open(directory, VaultOpenIntent.restoreFromPhrase, store);
    try {
      return await files(env, directory);
    } finally {
      await env.close();
      directory.deleteSync(recursive: true);
    }
  }

  /// The vault still runs from Telegram with nothing lost.
  Future<void> expectUnchanged(Set<String> before) async {
    expect(await remoteIds(), before);
    expect(await credentials.readBackend(), vaultBackendTelegram);
    await reopen();
    expect(environment.gateway, same(telegram));
    expect(await files(), contents);
  }
}

Matcher _problem(LocalConversionProblem problem) => throwsA(
      isA<LocalConversionException>()
          .having((error) => error.problem, 'problem', problem),
    );

void main() {
  ensureHostSqlCipherForTests();
  final skip = hostSqlCipherSkipReason;

  test('moves everything here, then syncs without uploading files again',
      () async {
    final f = await _Fixture.open();
    final ids = await f.remoteIds();
    final progress = <(int, int)>[];
    await f.convert(onProgress: (done, total) => progress.add((done, total)));
    expect(progress.first, (0, ids.length));
    expect(progress.last, (ids.length, ids.length));
    expect(f.telegram.downloads.toSet(), ids);

    // Quitting right here must still open the copy on this computer.
    expect(await f.credentials.readBackend(), vaultBackendTelegram);
    await f.reopen();
    expect(await f.credentials.readBackend(), vaultBackendLocal);
    expect(f.environment.gateway, isA<LocalGateway>());
    f.telegram.offline = true;
    expect(await f.files(), f.contents);
    f.telegram.offline = false;

    // The local list alone rebuilds the vault too.
    final rebuilt = OrbitDatabase.memory();
    addTearDown(rebuilt.close);
    await MetadataSync(
      gateway: f.environment.metadata,
      metadataKey: f.session.metadataKey,
      snapshotKey: f.session.snapshotKey,
      vaultId: f.session.vaultId,
    ).restoreInto(rebuilt);
    expect(
      snapshotItems(await readVaultSnapshot(rebuilt)),
      snapshotItems(await readVaultSnapshot(f.db)),
    );

    final sent = f.telegram.sends.length;
    final engine = f.newEngine();
    expect(await engine.isEnabled(), isTrue);
    await engine.syncNow();
    expect(engine.status.phase, SyncPhase.upToDate);
    expect(f.telegram.sends, hasLength(sent));
    expect(f.metadata.messageCount, 1);
    expect(await f.restored(), f.contents);

    await f.vault.importFile(null, 'new.bin', _bytes(500, 41));
    await engine.syncNow();
    expect(f.telegram.sends, hasLength(sent + 1));
    expect((await f.restored())['new.bin'], _bytes(500, 41));

    await engine.setEnabled(false);
    expect(engine.status.phase, SyncPhase.off);
    await f.reopen();
    expect(f.environment.gateway, isA<LocalGateway>());
    expect(await f.newEngine().isEnabled(), isFalse);
  }, skip: skip);

  test('stopping changes nothing and trying again continues', () async {
    final f = await _Fixture.open();
    final ids = await f.remoteIds();
    var stop = false;
    await expectLater(
      f.convert(
        onProgress: (done, _) => stop = done == 2,
        isCancelled: () => stop,
      ),
      throwsA(isA<LocalConversionCancelled>()),
    );
    await f.expectUnchanged(ids);

    f.telegram.downloads.clear();
    await f.convert();
    expect(f.telegram.downloads, hasLength(ids.length - 2));
    await f.reopen();
    f.telegram.offline = true;
    expect(await f.files(), f.contents);
  }, skip: skip);

  test('a damaged download never becomes the main copy', () async {
    final f = await _Fixture.open();
    final ids = await f.remoteIds();
    f.telegram.damaged = ids.last;
    await expectLater(f.convert(), throwsA(anything));
    f.telegram.damaged = null;
    await f.expectUnchanged(ids);
  }, skip: skip);

  test('a downloaded part that went missing is downloaded again', () async {
    final f = await _Fixture.open();
    var stop = false;
    await expectLater(
      f.convert(
        onProgress: (done, _) => stop = done == 1,
        isCancelled: () => stop,
      ),
      throwsA(isA<LocalConversionCancelled>()),
    );
    final saved = await f.db.select(f.db.syncParts).getSingle();
    File('${f.environment.root.path}/gateway/parts/${saved.localFileId}.part')
        .deleteSync();
    await f.convert();
    await f.reopen();
    f.telegram.offline = true;
    expect(await f.files(), f.contents);
  }, skip: skip);

  test('refuses when another device changed the vault', () async {
    final f = await _Fixture.open();
    final ids = await f.remoteIds();
    final directory = Directory.systemTemp.createTempSync('orbit-phone-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final store = InMemoryTelegramCredentialStore();
    await store.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      chatId: f.telegram.chatId,
      backend: vaultBackendTelegram,
    );
    final phone =
        await f._open(directory, VaultOpenIntent.restoreFromPhrase, store);
    await f.vaultFor(phone, directory).createFolder(null, 'From phone');
    await phone.close();

    final messages = f.metadata.messageCount;
    await expectLater(
      f.convert(),
      _problem(LocalConversionProblem.changedElsewhere),
    );
    expect(f.telegram.downloads, isEmpty);
    expect(f.metadata.messageCount, messages);
    await f.expectUnchanged(ids);
  }, skip: skip);

  test('refuses while an upload is unfinished', () async {
    final f = await _Fixture.open();
    final entry = (await f.db.allVersionsWithParts()).first;
    await (f.db.update(f.db.parts)
          ..where((row) => row.versionId.equals(entry.version.id)))
        .write(const PartsCompanion(chatId: Value(pendingUploadChatId)));
    await expectLater(
      f.convert(),
      _problem(LocalConversionProblem.unfinishedTransfers),
    );
    expect(f.telegram.downloads, isEmpty);
  }, skip: skip);
}
