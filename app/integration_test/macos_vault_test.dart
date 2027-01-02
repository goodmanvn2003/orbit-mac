import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbit/mac/mac_files.dart';
import 'package:orbit/core_crypto/block_cipher.dart';
import 'package:orbit/core_crypto/crypto_worker.dart';
import 'package:orbit/core_models/background_work.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/library/archive_service.dart';
import 'package:orbit/telegram_gateway/local_gateway.dart';
import 'package:orbit/transfers/transfer_queue.dart';
import 'package:orbit/vault/local_metadata_gateway.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/vault_service.dart';
import 'package:path/path.dart' as p;

// Runs inside the sandboxed Mac app with the bundled SQLCipher:
//   flutter test integration_test/macos_vault_test.dart -d macos
// The key lives in memory, so this does not cover the Keychain.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final key = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
  late Directory root;
  late File dbFile;
  late OrbitDatabase openDb;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('orbit-macos-vault-');
    dbFile = File(p.join(root.path, 'orbit.sqlite'));
  });
  tearDown(() => root.delete(recursive: true));

  Future<T> withVault<T>(
    Future<T> Function(VaultService service, TransferQueue queue) body,
  ) async {
    final data = await Directory(p.join(root.path, 'data')).create();
    final app = await Directory(p.join(root.path, 'app')).create();
    final db = OrbitDatabase.at(dbFile, databaseKeyHex: databaseKeyFor(key));
    openDb = db;
    final session = VaultSession.fromMasterKey(key);
    final gateway = await LocalGateway.open(data);
    var tick = 0;
    final service = VaultService(
      db: db,
      gateway: gateway,
      metadataGateway: LocalMetadataGateway(data),
      session: session,
      clockFactory: () => HybridClock(
        physicalMillis: DateTime.now().millisecondsSinceEpoch,
        counter: ++tick,
        deviceId: 'macos-test',
      ),
      appDirectory: app,
    );
    final queue = TransferQueue(
      db: db,
      vault: service,
      gateway: gateway,
      stagingRoot: Directory(p.join(root.path, 'staging')),
      session: session,
      localFirstIngest: true,
    );
    try {
      return await body(service, queue);
    } finally {
      await queue.dispose();
      await db.close();
    }
  }

  testWidgets('asks macOS about free space and copied files', (tester) async {
    final free = await MacFinder.freeSpace(Directory.systemTemp.path);
    expect(free, greaterThan(0));
    expect(await MacFinder.clipboard(), isA<List<String>>());
  });

  testWidgets('imports, encrypts, and reopens a vault', (tester) async {
    await tester.runAsync(() async {
      final bytes = Uint8List.fromList(
        List<int>.generate(300000, (i) => (i * 31 + i ~/ 7) & 0xff),
      );
      final original = File(p.join(root.path, 'original.bin'));
      await original.writeAsBytes(bytes, flush: true);

      final nodeId = await withVault((service, queue) async {
        final jobId = await queue.enqueueUpload(
          name: 'original.bin',
          source: original,
        );
        final job = await queue
            .watchJobs()
            .map((jobs) => jobs.where((j) => j.id == jobId).firstOrNull)
            .firstWhere((j) => j == null || j.state == JobState.complete.index)
            .timeout(const Duration(seconds: 30));
        expect(job, isNotNull);
        final json = jsonDecode(job!.payload) as Map<String, Object?>;
        return UploadJob.fromJson(json).nodeId;
      });

      expect(await original.readAsBytes(), bytes);
      expect(runsWorkInBackground, isTrue);
      expect(defaultBlockCipher.name, 'libsodium');
      expect(CryptoWorker.instance.spawnedWorkerCount, greaterThan(0));
      final header = String.fromCharCodes(
        (await dbFile.readAsBytes()).take(15),
      );
      expect(header, isNot('SQLite format 3'));

      await withVault((service, queue) async {
        final exported = File(p.join(root.path, 'exported.bin'));
        await service.exportNodeToFile(nodeId, exported);
        expect(await exported.readAsBytes(), bytes);
      });
    });
  });

  testWidgets('compresses in the background and queues the ZIP',
      (tester) async {
    await tester.runAsync(() async {
      await withVault((service, queue) async {
        final folder = await service.createFolder(null, 'docs');
        await service.importFile(folder, 'a.txt', List.filled(300000, 65));
        final zips = ArchiveService(
          db: openDb,
          vault: service,
          saveZip: (parentId, name, bytes) =>
              queue.enqueueBytes(parentId: parentId, name: name, bytes: bytes),
        );
        final id = await zips.createZipFromNodes([folder], parentId: null);
        await queue
            .watchJobs()
            .firstWhere(
              (jobs) => jobs.single.state == JobState.complete.index,
            )
            .timeout(const Duration(seconds: 30));
        final names = [for (final e in await zips.listEntries(id)) e.path];
        expect(names, contains('docs/a.txt'));
      });
    });
  });

  testWidgets('a wrong key cannot open the database', (tester) async {
    await tester.runAsync(() async {
      await withVault((service, queue) => queue.start());
      final wrong = OrbitDatabase.at(
        dbFile,
        databaseKeyHex: databaseKeyFor(List<int>.filled(32, 9)),
      );
      await expectLater(
        wrong.customSelect('SELECT count(*) FROM sqlite_master').get(),
        throwsA(anything),
      );
      await wrong.close();
    });
  });
}
