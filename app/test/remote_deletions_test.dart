import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/telegram_gateway/fake_gateway.dart';
import 'package:orbit/vault/metadata_sync.dart';
import 'package:orbit/vault/recovery_phrase.dart';
import 'package:orbit/vault/remote_deletions.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/vault_service.dart';

class _Telegram extends FakeGateway {
  _Telegram() : super(chatId: '-100777');

  var offline = false;

  @override
  Future<void> deletePartRefs(Iterable<PartRef> refs) {
    if (offline) throw const GatewayFailure('offline');
    return super.deletePartRefs(refs);
  }
}

class _Channel extends InMemoryMetadataGateway {
  var offline = false;

  @override
  Future<String> postTracked(List<int> bytes) {
    if (offline) throw const GatewayFailure('offline');
    return super.postTracked(bytes);
  }
}

class _Device {
  _Device(this.telegram, this.channel, this.name) {
    addTearDown(db.close);
    addTearDown(() => directory.deleteSync(recursive: true));
  }

  final _Telegram telegram;
  final _Channel channel;
  final String name;
  final db = OrbitDatabase.memory();
  final directory = Directory.systemTemp.createTempSync('orbit-remote-');
  final session =
      VaultSession.fromMasterKey(generateMasterKey(random: Random(5)));
  var _tick = 0;

  late final vault = newVault();

  VaultService newVault() => VaultService(
        db: db,
        gateway: telegram,
        metadataGateway: channel,
        session: session,
        clockFactory: () => HybridClock(
          physicalMillis: 1700000000000 + ++_tick,
          counter: 0,
          deviceId: name,
        ),
        appDirectory: directory,
      );

  Future<void> restore() =>
      VaultService.restore(db, session, telegram, channel);

  Future<void> purge(String id) async {
    await vault.delete(id);
    await vault.purge(id);
  }
}

Uint8List _bytes(int length, int seed) => Uint8List.fromList(
      [for (var i = 0; i < length; i++) (i * 31 + seed) & 0xff],
    );

void main() {
  late _Telegram telegram;
  late _Channel channel;
  late _Device mac;

  setUp(() {
    telegram = _Telegram();
    channel = _Channel();
    mac = _Device(telegram, channel, 'mac');
  });

  RemoteDeletions runner(VaultService vault) {
    final deletions =
        RemoteDeletions(vault, retryDelay: const Duration(hours: 1));
    addTearDown(deletions.dispose);
    return deletions;
  }

  test('only a permanent delete removes the Telegram copy', () async {
    final a = await mac.vault.importFile(null, 'a.bin', _bytes(900, 1));
    final b = await mac.vault.importFile(null, 'b.bin', _bytes(900, 2));
    final deletions = runner(mac.vault);
    await deletions.start();
    final seen = <RemoteDeletionPhase?>[];
    deletions.watch().listen((status) => seen.add(status?.phase));

    await mac.vault.delete(a);
    await deletions.run();
    expect(telegram.storedPartCount, 2);

    // Purging starts the removal by itself.
    await mac.vault.purge(a);
    await pumpEventQueue();
    await deletions.run();
    expect(telegram.storedPartCount, 1);
    expect(await mac.vault.readFileBytes(b), _bytes(900, 2));
    expect(seen, contains(RemoteDeletionPhase.deleting));
    expect(deletions.status, isNull);
  });

  test('data that a copy or a bundled file still uses stays', () async {
    final a = await mac.vault.importFile(null, 'a.bin', _bytes(900, 1));
    final copy = await mac.vault.duplicate(a);
    final bundled = await mac.vault.importFilesBundled([
      (parentId: null, name: 'b.txt', bytes: _bytes(300, 2)),
      (parentId: null, name: 'c.txt', bytes: _bytes(300, 3)),
    ]);
    final deletions = runner(mac.vault);
    expect(telegram.storedPartCount, 2);

    await mac.purge(a);
    await mac.purge(bundled.first);
    await deletions.run();
    expect(telegram.storedPartCount, 2);
    expect(await mac.vault.readFileBytes(copy), _bytes(900, 1));
    expect(await mac.vault.readFileBytes(bundled.last), _bytes(300, 3));

    await mac.vault.deleteMany([copy, bundled.last]);
    await mac.vault.emptyTrash();
    await deletions.run();
    expect(telegram.storedPartCount, 0);
  });

  test('offline, nothing goes before the file list, and a restart finishes',
      () async {
    final a = await mac.vault.importFile(null, 'a.bin', _bytes(900, 1));
    await mac.vault.delete(a);
    channel.offline = true;
    await expectLater(mac.vault.purge(a), throwsA(anything));
    final first = runner(mac.vault);
    await first.run();
    expect(first.status!.phase, RemoteDeletionPhase.waiting);
    // Telegram still lists the file, so its data must still be there.
    expect(telegram.storedPartCount, 1);

    channel.offline = false;
    telegram.offline = true;
    await first.run();
    expect(first.status!.phase, RemoteDeletionPhase.waiting);
    await first.dispose();

    telegram.offline = false;
    final restarted = runner(mac.newVault());
    await restarted.start();
    expect(telegram.storedPartCount, 0);
    expect(restarted.status, isNull);
    final phone = _Device(telegram, channel, 'phone');
    await phone.restore();
    expect(
      (await phone.db.allNodes()).where((node) => !node.isDeleted),
      isEmpty,
    );
  });

  test('keeps the data when another device may use it', () async {
    final a = await mac.vault.importFile(null, 'a.bin', _bytes(900, 1));
    final phone = _Device(telegram, channel, 'phone');
    await phone.restore();
    final copy = await phone.vault.duplicate(a);

    final deletions = runner(mac.vault);
    await mac.purge(a);
    await deletions.run();
    expect(deletions.status!.phase, RemoteDeletionPhase.kept);
    expect(telegram.storedPartCount, 1);
    expect(await phone.vault.readFileBytes(copy), _bytes(900, 1));
    // It is reported once and not tried again.
    await deletions.run();
    expect(deletions.status!.phase, RemoteDeletionPhase.kept);
    expect(telegram.storedPartCount, 1);
  });
}
