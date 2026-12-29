import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbit/core_models/background_work.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/telegram_gateway/local_gateway.dart';
import 'package:orbit/transfers/transfer_queue.dart';
import 'package:orbit/vault/local_metadata_gateway.dart';
import 'package:orbit/vault/media_thumbnail_bridge.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/vault_service.dart';
import 'package:orbit/viewer/orbit_player.dart';
import 'package:path/path.dart' as p;

import 'media_clip.dart';

// Plays an encrypted clip with AVPlayer inside the sandboxed Mac app:
//   flutter test integration_test/macos_media_test.dart -d macos
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final key = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
  late Directory root;
  late OrbitDatabase db;
  late VaultService service;
  late TransferQueue queue;
  late DateTime started;

  setUp(() async {
    started = DateTime.now().subtract(const Duration(seconds: 2));
    root = await Directory.systemTemp.createTemp('orbit-macos-media-');
    final data = await Directory(p.join(root.path, 'data')).create();
    final session = VaultSession.fromMasterKey(key);
    final gateway = await LocalGateway.open(data);
    db = OrbitDatabase.at(
      File(p.join(root.path, 'orbit.sqlite')),
      databaseKeyHex: databaseKeyFor(key),
    );
    var tick = 0;
    service = VaultService(
      db: db,
      gateway: gateway,
      metadataGateway: LocalMetadataGateway(data),
      session: session,
      clockFactory: () => HybridClock(
        physicalMillis: DateTime.now().millisecondsSinceEpoch,
        counter: ++tick,
        deviceId: 'macos-test',
      ),
      appDirectory: await Directory(p.join(root.path, 'app')).create(),
    );
    queue = TransferQueue(
      db: db,
      vault: service,
      gateway: gateway,
      stagingRoot: Directory(p.join(root.path, 'staging')),
      session: session,
      localFirstIngest: true,
    );
  });
  tearDown(() async {
    await queue.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  Future<MediaStreamHandle> openStream(String name, List<int> bytes) async {
    final original = File(p.join(root.path, name));
    await original.writeAsBytes(bytes, flush: true);
    await queue.enqueueUpload(name: name, source: original);
    late NodeRow node;
    await _until(() async {
      final nodes = await db.select(db.nodes).get();
      final found = nodes.where((row) => row.name == name);
      if (found.isEmpty) return false;
      node = found.first;
      try {
        await service.exportNodeToFile(
          node.id,
          File(p.join(root.path, 'check.bin')),
        );
        return true;
      } on Object {
        return false;
      }
    });
    await original.delete();
    await File(p.join(root.path, 'check.bin')).delete();
    return service.openMediaStream(node.id);
  }

  testWidgets('plays, seeks, and switches tracks', (tester) async {
    expect(nativeMediaAvailable, isTrue);
    final handle = await openStream('clip.mp4', mediaClip);
    final player = OrbitMedia3Player();
    final textureId = await player.create();
    expect(textureId, isNotNull);
    expect(
      await player.open(
        handle.url,
        startPosition: const Duration(seconds: 1),
        autoPlay: false,
      ),
      isTrue,
      reason: player.state.error,
    );
    expect(player.state.duration.inSeconds, 6);
    // Recorded as 160x96 and turned upright.
    await _until(() async => player.state.videoWidth > 0);
    expect((player.state.videoWidth, player.state.videoHeight), (96, 160));
    expect(player.state.audioTracks, hasLength(2));
    expect(player.state.subtitleTracks, hasLength(1));

    final boundary = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: boundary,
            child: SizedBox(
              width: 96,
              height: 160,
              child: OrbitVideoSurface(textureId: textureId!),
            ),
          ),
        ),
      ),
    );
    // Turning the picture puts its left half on top.
    await _until(() async {
      await tester.pump();
      final render = boundary.currentContext!.findRenderObject()!;
      final image =
          await (render as RenderRepaintBoundary).toImage(pixelRatio: 1);
      final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      int at(int x, int y, int channel) =>
          pixels!.getUint8((y * 96 + x) * 4 + channel);
      return at(48, 30, 0) > 150 &&
          at(48, 30, 2) < 90 &&
          at(48, 130, 2) > 150 &&
          at(48, 130, 0) < 90;
    });

    expect(await player.setVolume(0), isTrue);
    expect(await player.play(), isTrue);
    await _until(() async => player.state.playing);
    await _until(
      () async => player.state.position > const Duration(milliseconds: 1500),
    );
    expect(
      await player.selectAudioTrack(player.state.audioTracks[1]),
      isTrue,
    );
    await _until(() async => player.state.selectedAudio?.trackIndex == 1);

    expect(
      await player.selectSubtitleTrack(player.state.subtitleTracks.first),
      isTrue,
    );
    expect(await player.seekTo(const Duration(seconds: 4)), isTrue);
    await _until(() async => player.state.cues.contains('Second line'));
    expect(player.state.position.inMilliseconds, greaterThanOrEqualTo(4000));
    await _until(() async => player.state.ended);

    // The clip can be replayed from the end.
    expect(await player.seekTo(Duration.zero), isTrue);
    expect(await player.play(), isTrue);
    await _until(() async => player.state.playing && !player.state.ended);
    expect(await player.pause(), isTrue);
    await _until(() async => !player.state.playing);

    await _expectNoPlaintext(root, started);
    player.dispose();
    await handle.stop();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reports a file that cannot play', (tester) async {
    final junk = List<int>.generate(50000, (i) => (i * 31 + i ~/ 7) & 0xff);
    final handle = await openStream('broken.mp4', junk);
    final player = OrbitMedia3Player();
    await player.create();
    expect(await player.open(handle.url), isFalse);
    expect(player.state.error, startsWith('ERROR_CODE_PLAYBACK'));
    player.dispose();
    await handle.stop();
  });

  testWidgets('makes an upright video thumbnail', (tester) async {
    final handle = await openStream('clip.mp4', mediaClip);
    final entry = await MediaThumbnailBridge().extractVideoFrame(handle.url);
    expect(entry, isNotNull);
    final codec = await ui.instantiateImageCodec(entry!.jpegBytes);
    final image = (await codec.getNextFrame()).image;
    expect(image.height, greaterThan(image.width));
    expect(entry.color[0], greaterThan(entry.color[1]));
    expect(entry.color[2], greaterThan(entry.color[1]));
    await _expectNoPlaintext(root, started);
    await handle.stop();
  });
}

Future<void> _until(Future<bool> Function() done) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (!await done()) {
    if (DateTime.now().isAfter(deadline)) fail('timed out waiting');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Searches every file the app wrote during the test for a piece of the clip.
Future<void> _expectNoPlaintext(Directory root, DateTime since) async {
  final needle = String.fromCharCodes(mediaClip.sublist(9000, 9032));
  bool holdsClip(List<int> bytes) =>
      String.fromCharCodes(bytes).contains(needle);
  expect(holdsClip(mediaClip), isTrue);

  // The container's Data folder holds the app's caches and temporary files.
  final container = Directory(Platform.environment['HOME']!);
  expect(container.path, contains('/Containers/'));
  var checked = 0;
  for (final top in {container.path, root.path, Directory.systemTemp.path}) {
    final files = Directory(top)
        .list(recursive: true, followLinks: false)
        .handleError((Object _) {});
    await for (final entity in files) {
      if (entity is! File) continue;
      try {
        if ((await entity.lastModified()).isBefore(since)) continue;
        if (await entity.length() > 64 * 1024 * 1024) continue;
        checked++;
        expect(
          holdsClip(await entity.readAsBytes()),
          isFalse,
          reason: 'decrypted media in ${p.basename(entity.path)}',
        );
      } on FileSystemException {
        // Removed while the search ran.
      }
    }
  }
  expect(checked, greaterThan(0));
}
