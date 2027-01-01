import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/mac/mac_import.dart';
import 'package:orbit/mac/mac_nav.dart';
import 'package:orbit/main.dart';
import 'package:orbit/vault/vault_service.dart';
import 'package:path/path.dart' as p;

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  const meta = LogicalKeyboardKey.metaLeft;
  const files = MethodChannel('orbit/files');

  late Directory disk;
  late List<String> clipboard;
  late List<String> chosen;
  int? free;

  setUp(() {
    disk = Directory.systemTemp.createTempSync('orbit_finder');
    clipboard = [];
    chosen = [];
    free = null;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      files,
      (call) async => switch (call.method) {
        'clipboard' => clipboard,
        'freeSpace' => free,
        _ => chosen,
      },
    );
    var mark = 1;
    messenger.setMockMethodCallHandler(
      const MethodChannel('orbit/window'),
      (call) async => switch (call.method) {
        'takeClipboard' => ++mark,
        'clipboardMark' => mark,
        _ => null,
      },
    );
  });
  tearDown(() => disk.deleteSync(recursive: true));

  Finder key(String value) => find.byKey(ValueKey(value));

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
        tester.element(find.byType(OrbitApp)),
        listen: false,
      );

  String write(String path, String text) {
    final file = File(p.join(disk.path, path))
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
    return file.path;
  }

  /// Imports and exports use real files.
  Future<void> settle(WidgetTester tester, [bool Function()? until]) async {
    for (var i = 0; i < 400; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 20));
      if (until == null ? i >= 25 : until()) break;
    }
    if (until != null) expect(until(), isTrue);
    await tester.pump(const Duration(milliseconds: 400));
  }

  bool idle(WidgetTester tester) =>
      container(tester).read(macImportProvider) == null;

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey pressed, {
    LogicalKeyboardKey? holding,
  }) async {
    if (holding != null) await tester.sendKeyDownEvent(holding);
    await tester.sendKeyEvent(pressed);
    if (holding != null) await tester.sendKeyUpEvent(holding);
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<Object?> finder(
    WidgetTester tester,
    String method, [
    Offset at = Offset.zero,
    List<String> paths = const [],
  ]) async {
    Object? answer;
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      files.name,
      files.codec.encodeMethodCall(
        MethodCall(method, {'x': at.dx, 'y': at.dy, 'paths': paths}),
      ),
      (reply) => answer = files.codec.decodeEnvelope(reply!),
    );
    await tester.pump();
    return answer;
  }

  Future<void> finish(WidgetTester tester) async {
    // The upload queue writes a snapshot a moment after the last file.
    await settle(tester);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    await stopUi(tester);
  }

  Future<UiApp> start(WidgetTester tester) =>
      startUi(tester, width: 1280, height: 800);

  Future<void> open(WidgetTester tester, String id, String name) async {
    container(tester).read(macNavProvider.notifier).go(
          MacLocation.folder([FolderCrumb(id: id, name: name)]),
        );
    await tester.pumpAndSettle();
  }

  /// Everything below [parent], with the text of each file.
  Future<Map<String, String>> tree(
    WidgetTester tester,
    UiApp app,
    String? parent, [
    String prefix = '',
  ]) async {
    final result = <String, String>{};
    for (final row in await app.db.childrenOf(parent)) {
      final path = '$prefix${row.name}';
      if (row.kind == 0) {
        result['$path/'] = '';
        result.addAll(await tree(tester, app, row.id, '$path/'));
      } else {
        await tester.runAsync(() async {
          final temp = await app.service.decryptToTempFile(row.id);
          result[path] = temp.readAsStringSync();
          await temp.delete();
        });
      }
    }
    return result;
  }

  Map<String, String> onDisk(String path) => {
        for (final entry in Directory(path).listSync(recursive: true))
          if (entry is File)
            p.relative(entry.path, from: path): entry.readAsStringSync(),
      };

  testWidgets('imports a folder with its folders, and leaves it alone',
      (tester) async {
    final app = await start(tester);
    write('Trip/a.txt', 'a');
    write('Trip/Sub/Deep/b.txt', 'b');
    write('Trip/.DS_Store', 'junk');
    write('Trip/.hidden', 'h');
    Directory(p.join(disk.path, 'Trip/Empty')).createSync();
    Link(p.join(disk.path, 'Trip/link')).createSync(disk.path);
    final before = onDisk(disk.path);
    chosen = [p.join(disk.path, 'Trip')];

    await press(tester, LogicalKeyboardKey.keyO, holding: meta);
    // The link is listed as left out.
    await settle(tester, () => key('mac-file-problems').evaluate().isNotEmpty);
    expect(find.textContaining('Trip/link'), findsOneWidget);
    expect(find.text('Files added: 3'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);

    expect(await tree(tester, app, null), {
      'Trip/': '',
      'Trip/.hidden': 'h',
      'Trip/a.txt': 'a',
      'Trip/Empty/': '',
      'Trip/Sub/': '',
      'Trip/Sub/Deep/': '',
      'Trip/Sub/Deep/b.txt': 'b',
    });
    expect(onDisk(disk.path), before);
    await finish(tester);
  }, variant: mac);

  testWidgets('drops from Finder go into the folder under the pointer',
      (tester) async {
    final app = await start(tester);
    final parent = await app.service.createFolder(null, 'Parent');
    final child = await app.service.createFolder(parent, 'Child');
    await open(tester, parent, 'Parent');
    final path = write('x.txt', 'x');
    final over = tester.getCenter(key('mac-file-$child'));

    expect(await finder(tester, 'drag', over), isTrue);
    await finder(tester, 'drop', over, [path]);
    await settle(tester, () => idle(tester));
    await settle(tester);
    expect((await app.db.childrenOf(child)).single.name, 'x.txt');

    // Beside the files, it goes into the open folder.
    const beside = Offset(1000, 700);
    expect(await finder(tester, 'drag', beside), isTrue);
    await finder(tester, 'drop', beside, [write('y.txt', 'y')]);
    await settle(tester, () => idle(tester));
    await settle(tester);
    expect(
      [for (final row in await app.db.childrenOf(parent)) row.name],
      ['Child', 'y.txt'],
    );

    // Resting on a folder opens it.
    await finder(tester, 'drag', over);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      container(tester).read(macNavProvider).current.folderId,
      child,
    );
    await finder(tester, 'dragEnd');

    // Not into Trash, and not while a question is open.
    final trash = tester.getCenter(find.text('Trash').first);
    expect(await finder(tester, 'drag', trash), isFalse);
    await finder(tester, 'drop', trash, [path]);
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(Scaffold).first),
        builder: (_) => const AlertDialog(title: Text('Question')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(await finder(tester, 'drag', beside), isFalse);
    expect(await app.service.trash(), isEmpty);
    await finish(tester);
  }, variant: mac);

  testWidgets('pasting files from Finder asks about taken names',
      (tester) async {
    final app = await start(tester);
    final parent = await app.service.createFolder(null, 'Parent');
    await app.service.importFile(parent, 'n.txt', utf8.encode('older'));
    await open(tester, parent, 'Parent');
    clipboard = [write('n.txt', 'new')];

    Future<void> paste(String choice) async {
      await press(tester, LogicalKeyboardKey.keyV, holding: meta);
      await settle(tester, () => key('mac-clash').evaluate().isNotEmpty);
      await tap(tester, key('mac-clash-$choice'));
      await settle(tester, () => idle(tester));
      await settle(tester);
    }

    await paste('skip');
    await paste('cancel');
    expect(await tree(tester, app, parent), {'n.txt': 'older'});
    await paste('both');
    expect(
      await tree(tester, app, parent),
      {'n.txt': 'older', 'n (2).txt': 'new'},
    );
    File(clipboard.single).writeAsStringSync('newest');
    await paste('replace');
    expect(
      await tree(tester, app, parent),
      {'n.txt': 'newest', 'n (2).txt': 'new'},
    );
    // The old one can be restored.
    expect([
      for (final node in await app.service.trash()) node.name
    ], [
      'n.txt',
    ]);
    await finish(tester);
  }, variant: mac);

  testWidgets('merges folders and offers to skip files it has', (tester) async {
    final app = await start(tester);
    final trip = await app.service.createFolder(null, 'Trip');
    final sub = await app.service.createFolder(trip, 'Sub');
    await app.service.importFile(sub, 'have.txt', utf8.encode('same'));
    await app.service.importFile(sub, 'c.txt', utf8.encode('old c'));
    final trashed =
        await app.service.importFile(null, 'gone.txt', utf8.encode('gone'));
    await app.service.deleteMany([trashed]);
    write('Trip/Sub/have.txt', 'same');
    write('Trip/Sub/c.txt', 'new');
    // Only in Trash, so it does not count as being in the vault.
    write('Trip/gone.txt', 'gone');
    chosen = [p.join(disk.path, 'Trip')];
    await press(tester, LogicalKeyboardKey.keyO, holding: meta);
    await settle(tester, () => key('mac-import').evaluate().isNotEmpty);
    expect(
      find.text('Skip files already in the vault (1)'),
      findsOneWidget,
    );
    await tap(tester, key('mac-import-skip'));
    await tap(tester, key('mac-import-confirm'));
    await settle(tester, () => key('mac-clash').evaluate().isNotEmpty);
    await tap(tester, key('mac-clash-merge'));
    await settle(tester, () => idle(tester));
    await settle(tester);
    expect(await tree(tester, app, null), {
      'Trip/': '',
      'Trip/gone.txt': 'gone',
      'Trip/Sub/': '',
      'Trip/Sub/c.txt': 'old c',
      'Trip/Sub/c (2).txt': 'new',
      'Trip/Sub/have.txt': 'same',
    });
    await finish(tester);
  }, variant: mac);

  testWidgets('large imports ask first, stop, and need enough space',
      (tester) async {
    final app = await start(tester);
    for (var i = 0; i < 150; i++) {
      write('Many/f$i.txt', 'text $i');
    }
    chosen = [p.join(disk.path, 'Many')];
    free = 10;
    await press(tester, LogicalKeyboardKey.keyO, holding: meta);
    await settle(tester, () => key('mac-import').evaluate().isNotEmpty);
    expect(find.textContaining('Not enough free space'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(key('mac-import-confirm')).onPressed,
      isNull,
    );
    await tap(tester, key('mac-import-cancel'));
    expect(await app.db.childrenOf(null), isEmpty);

    free = 1 << 40;
    await press(tester, LogicalKeyboardKey.keyO, holding: meta);
    await settle(tester, () => key('mac-import').evaluate().isNotEmpty);
    await tap(tester, key('mac-import-confirm'));
    int done() => container(tester).read(macImportProvider)?.done ?? 0;
    await settle(tester, () => done() > 3);
    await tap(tester, key('mac-import-pause'));
    await settle(tester);
    final paused = done();
    await settle(tester);
    expect(done(), paused);
    expect(find.textContaining('Import paused'), findsOneWidget);
    await tap(tester, key('mac-import-resume'));
    await settle(tester, () => done() > paused);
    await tap(tester, key('mac-import-stop'));
    await settle(tester, () => idle(tester));
    final folder = (await app.db.childrenOf(null)).single.id;
    final kept = (await app.db.childrenOf(folder)).length;
    expect(kept, inInclusiveRange(4, 149));
    expect(find.text('Import stopped. Files added: $kept'), findsOneWidget);
    await finish(tester);
  }, variant: mac);

  testWidgets('one unreadable file does not stop the rest or replace anything',
      (tester) async {
    final app = await start(tester);
    await app.service.createFolder(null, 'Mix');
    write('Mix/good.txt', 'good');
    final bad = write('Mix/bad.txt', 'bad');
    Process.runSync('chmod', ['000', bad]);
    chosen = [p.join(disk.path, 'Mix')];
    await press(tester, LogicalKeyboardKey.keyO, holding: meta);
    await settle(tester, () => key('mac-clash').evaluate().isNotEmpty);
    await tap(tester, key('mac-clash-replace'));
    await settle(tester, () => key('mac-file-problems').evaluate().isNotEmpty);
    expect(find.textContaining('Mix/bad.txt'), findsOneWidget);
    expect(await tree(tester, app, null), {
      'Mix/': '',
      'Mix (2)/': '',
      'Mix (2)/good.txt': 'good',
    });
    expect(await app.service.trash(), isEmpty);
    Process.runSync('chmod', ['644', bad]);
    await finish(tester);
  }, variant: mac);

  testWidgets('exports a mixed selection and never overwrites unasked',
      (tester) async {
    final app = await start(tester);
    final parent = await app.service.createFolder(null, 'Parent');
    final sub = await app.service.createFolder(parent, 'Sub');
    await app.service.createFolder(sub, 'Empty');
    await app.service.importFile(sub, 'in.txt', utf8.encode('in'));
    await app.service.importFile(parent, 'n.txt', utf8.encode('vault'));
    await open(tester, parent, 'Parent');
    final target = Directory(p.join(disk.path, 'out'))..createSync();
    chosen = [target.path];

    Future<void> export() async {
      await press(tester, LogicalKeyboardKey.keyA, holding: meta);
      await press(tester, LogicalKeyboardKey.keyE, holding: meta);
      await settle(tester);
    }

    await export();
    await settle(
      tester,
      () => find.text('Files exported: 2').evaluate().isNotEmpty,
    );
    expect(onDisk(target.path), {'Sub/in.txt': 'in', 'n.txt': 'vault'});
    expect(Directory(p.join(target.path, 'Sub/Empty')).existsSync(), isTrue);

    write('out/n.txt', 'mine');
    write('out/sub/in.txt', 'mine');
    await export();
    // Folders on the disk can be merged but not replaced.
    expect(key('mac-clash-replace'), findsNothing);
    await tap(tester, key('mac-clash-merge'));
    await settle(tester);
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    await tap(tester, key('mac-clash-both'));
    await settle(
      tester,
      () => File(p.join(target.path, 'n (2).txt')).existsSync(),
    );
    await settle(tester);
    // Nothing half-written stays behind.
    expect(onDisk(target.path), hasLength(4));
    expect(File(p.join(target.path, 'n.txt')).readAsStringSync(), 'mine');
    expect(
      File(p.join(target.path, 'n (2).txt')).readAsStringSync(),
      'vault',
    );
    expect(
      File(p.join(target.path, 'Sub/in (2).txt')).readAsStringSync(),
      'in',
    );

    await export();
    await tap(tester, key('mac-clash-skip'));
    await settle(tester);
    await tap(tester, key('mac-clash-replace'));
    final replaced = File(p.join(target.path, 'n.txt'));
    await settle(
      tester,
      () => replaced.existsSync() && replaced.readAsStringSync() == 'vault',
    );
    await settle(tester);
    expect(onDisk(target.path), hasLength(4));
    await finish(tester);
  }, variant: mac);

  testWidgets('a cancelled export leaves no partial file', (tester) async {
    final app = await start(tester);
    final id = await app.service.importFile(null, 'a.txt', [1, 2, 3]);
    final cancellation = ExportCancellation()..cancel();
    final result = await tester.runAsync(
      () => app.service.exportNodes(
        [id],
        disk,
        cancellation: cancellation,
      ),
    );
    expect(result!.cancelled, isTrue);
    expect(disk.listSync(), isEmpty);
    await finish(tester);
  }, variant: mac);
}
