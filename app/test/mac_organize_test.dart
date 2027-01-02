import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/library/undo_history.dart';
import 'package:orbit/mac/mac_nav.dart';
import 'package:orbit/main.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  const meta = LogicalKeyboardKey.metaLeft;
  const shift = LogicalKeyboardKey.shiftLeft;
  const alt = LogicalKeyboardKey.altLeft;

  Finder key(String value) => find.byKey(ValueKey(value));
  Finder tile(String id) => key('mac-file-$id');

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
        tester.element(find.byType(OrbitApp)),
        listen: false,
      );

  Future<void> go(WidgetTester tester, String? id, [String name = 'x']) async {
    container(tester).read(macNavProvider.notifier).go(
          id == null
              ? const MacLocation(MacPlace.folders)
              : MacLocation.folder([FolderCrumb(id: id, name: name)]),
        );
    await tester.pumpAndSettle();
  }

  Future<void> click(
    WidgetTester tester,
    Finder target, {
    LogicalKeyboardKey? holding,
  }) async {
    if (holding != null) await tester.sendKeyDownEvent(holding);
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    if (holding != null) await tester.sendKeyUpEvent(holding);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey pressed, [
    List<LogicalKeyboardKey> holding = const [meta],
  ]) async {
    for (final held in holding) {
      await tester.sendKeyDownEvent(held);
    }
    await tester.sendKeyEvent(pressed);
    for (final held in holding.reversed) {
      await tester.sendKeyUpEvent(held);
    }
    await tester.pumpAndSettle();
  }

  Future<TestGesture> dragTo(
    WidgetTester tester,
    Finder from,
    Offset to,
  ) async {
    final gesture = await tester.startGesture(
      tester.getCenter(from),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(4, 0));
    await tester.pump();
    expect(key('mac-drag-label'), findsNothing);
    await gesture.moveBy(const Offset(8, 0));
    await tester.pump();
    expect(key('mac-drag-label'), findsOneWidget);
    await gesture.moveTo(to);
    await tester.pump();
    return gesture;
  }

  PlatformMenuItem menuItem(WidgetTester tester, String start) {
    final bar = tester.widget<PlatformMenuBar>(find.byType(PlatformMenuBar));
    return [
      for (final menu in bar.menus.cast<PlatformMenu>())
        for (final group in menu.menus.cast<PlatformMenuItemGroup>())
          ...group.members,
    ].firstWhere((item) => item.label.startsWith(start));
  }

  /// Folders a and b, and files c.txt and d.txt, in an open folder.
  Future<(UiApp, String, List<String>)> open(WidgetTester tester) async {
    final app = await startUi(tester, width: 1280, height: 800);
    final parent = await app.service.createFolder(null, 'Trips');
    final ids = <String>[
      for (final name in ['a', 'b'])
        await app.service.createFolder(parent, name),
      for (final name in ['c.txt', 'd.txt'])
        await app.service.importFile(parent, name, utf8.encode(name)),
    ];
    await go(tester, parent, 'Trips');
    return (app, parent, ids);
  }

  /// Stands in for the macOS clipboard, whose [mark] changes with every copy.
  void mockClipboard(WidgetTester tester, int Function() mark) {
    const channel = MethodChannel('orbit/window');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => switch (call.method) {
        'takeClipboard' || 'clipboardMark' => mark(),
        _ => null,
      },
    );
    const files = MethodChannel('orbit/files');
    messenger.setMockMethodCallHandler(files, (_) async => <String>[]);
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      messenger.setMockMethodCallHandler(files, null);
    });
  }

  Future<List<String>> names(UiApp app, String? parent) async =>
      [for (final row in await app.db.childrenOf(parent)) row.name];

  testWidgets('Trash asks nothing, and Undo and Redo work and name the action',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    expect(menuItem(tester, 'Undo').onSelected, isNull);
    await click(tester, tile(ids[2]));
    await click(tester, tile(ids[0]), holding: meta);
    await press(tester, LogicalKeyboardKey.backspace);
    expect(key('delete-confirm-dialog'), findsNothing);
    expect(await names(app, parent), ['b', 'd.txt']);
    expect(menuItem(tester, 'Undo').label, 'Undo Move to Trash');

    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), ['a', 'b', 'c.txt', 'd.txt']);
    expect(menuItem(tester, 'Undo').onSelected, isNull);
    expect(menuItem(tester, 'Redo').label, 'Redo Move to Trash');
    await press(tester, LogicalKeyboardKey.keyZ, [meta, shift]);
    expect(await names(app, parent), ['b', 'd.txt']);
    // The menu bar does the same as the keys.
    menuItem(tester, 'Undo').onSelected!();
    await tester.pumpAndSettle();
    expect(await names(app, parent), ['a', 'b', 'c.txt', 'd.txt']);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('the Undo message and Command-Z do not undo twice',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    await click(tester, tile(ids[2]));
    await press(tester, LogicalKeyboardKey.backspace);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await names(app, parent), contains('c.txt'));
    expect(menuItem(tester, 'Undo').onSelected, isNull);
    expect(menuItem(tester, 'Redo').onSelected, isNotNull);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('copy, paste, move here, and duplicate', (tester) async {
    mockClipboard(tester, () => 1);
    final (app, parent, ids) = await open(tester);
    expect(menuItem(tester, 'Move here').onSelected, isNull);
    await click(tester, tile(ids[2]));
    await click(tester, tile(ids[3]), holding: shift);
    await press(tester, LogicalKeyboardKey.keyC);
    expect(menuItem(tester, 'Paste').onSelected, isNotNull);
    await go(tester, ids[0], 'a');
    await press(tester, LogicalKeyboardKey.keyV);
    expect(await names(app, ids[0]), ['c.txt', 'd.txt']);
    expect(await names(app, parent), ['a', 'b', 'c.txt', 'd.txt']);
    // Undoing a copy puts the copies in Trash.
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, ids[0]), isEmpty);
    expect(await app.service.trash(), hasLength(2));

    await go(tester, ids[1], 'b');
    await press(tester, LogicalKeyboardKey.keyV, [meta, alt]);
    expect(await names(app, ids[1]), ['c.txt', 'd.txt']);
    expect(await names(app, parent), ['a', 'b']);
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), ['a', 'b', 'c.txt', 'd.txt']);

    await go(tester, parent, 'Trips');
    await click(tester, tile(ids[2]));
    await press(tester, LogicalKeyboardKey.keyD);
    expect(await names(app, parent), contains('c (2).txt'));
    expect(menuItem(tester, 'Undo').label, 'Undo Copy');
    await stopUi(tester);
  }, variant: mac);

  testWidgets('files copied in another app replace the ones to paste',
      (tester) async {
    var mark = 1;
    mockClipboard(tester, () => mark);
    final (app, parent, ids) = await open(tester);
    await click(tester, tile(ids[2]));
    await press(tester, LogicalKeyboardKey.keyC);
    mark = 2;
    await press(tester, LogicalKeyboardKey.keyV);
    expect(await names(app, parent), hasLength(4));
    expect(
        find.textContaining('Copy files in Orbit or Finder'), findsOneWidget);
    expect(menuItem(tester, 'Move here').onSelected, isNull);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('dragging moves the selection and Option copies it',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    await click(tester, tile(ids[2]));
    await click(tester, tile(ids[3]), holding: meta);
    var gesture =
        await dragTo(tester, tile(ids[2]), tester.getCenter(tile(ids[0])));
    expect(find.text('2 items'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(await names(app, ids[0]), ['c.txt', 'd.txt']);
    expect(await names(app, parent), ['a', 'b']);
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), ['a', 'b', 'c.txt', 'd.txt']);

    // An item outside the selection is dragged alone.
    gesture =
        await dragTo(tester, tile(ids[3]), tester.getCenter(tile(ids[1])));
    await tester.sendKeyDownEvent(alt);
    await tester.pump();
    expect(key('mac-drag-copy'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(alt);
    expect(await names(app, ids[1]), ['d.txt']);
    expect(await names(app, parent), ['a', 'b', 'c.txt', 'd.txt']);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('drops that change nothing, and Escape', (tester) async {
    final (app, parent, ids) = await open(tester);
    const all = ['a', 'b', 'c.txt', 'd.txt'];
    // Beside the files, where they already are.
    var gesture = await dragTo(tester, tile(ids[2]), const Offset(700, 760));
    await gesture.up();
    await tester.pumpAndSettle();
    // A folder on itself, even with Option.
    await tester.sendKeyDownEvent(alt);
    gesture = await dragTo(
      tester,
      tile(ids[0]),
      tester.getCenter(tile(ids[0])) + const Offset(20, 0),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(alt);
    gesture =
        await dragTo(tester, tile(ids[2]), tester.getCenter(tile(ids[0])));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(key('mac-drag-label'), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(await names(app, parent), all);
    expect(await names(app, ids[0]), isEmpty);
    expect(menuItem(tester, 'Undo').onSelected, isNull);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('resting on a folder opens it, and the sidebar takes drops',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    var gesture =
        await dragTo(tester, tile(ids[2]), tester.getCenter(tile(ids[0])));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(key('mac-title')).data, 'a');
    await gesture.moveTo(const Offset(700, 600));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(await names(app, ids[0]), ['c.txt']);

    gesture = await dragTo(
      tester,
      tile(ids[2]),
      tester.getCenter(key('mac-sidebar-folder-$parent')),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(await names(app, parent), contains('c.txt'));

    await go(tester, parent, 'Trips');
    gesture = await dragTo(
      tester,
      tile(ids[3]),
      tester.getCenter(key('mac-sidebar-folders')),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(await names(app, null), ['Trips', 'd.txt']);

    gesture = await dragTo(
      tester,
      tile(ids[2]),
      tester.getCenter(key('mac-sidebar-trash')),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect((await app.service.trash()).single.id, ids[2]);
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), contains('c.txt'));
    await stopUi(tester);
  }, variant: mac);

  testWidgets('undo refuses what changed since and keeps filled folders',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    final history = container(tester).read(undoHistoryProvider);
    Future<void> move(String id, String? to) => history.track(
          UndoKind.move,
          ids: [id],
          () => app.service.moveMany([id], to),
        );

    // Changed since, for example by another device.
    await move(ids[2], ids[0]);
    await app.service.rename(ids[2], 'new.txt');
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(find.textContaining('have changed since then'), findsOneWidget);
    expect(await names(app, ids[0]), ['new.txt']);
    expect(menuItem(tester, 'Undo').onSelected, isNull);

    // The old name was taken meanwhile, so both files stay.
    await move(ids[3], ids[0]);
    await app.service.importFile(parent, 'd.txt', utf8.encode('other'));
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), containsAll(['d.txt', 'd (2).txt']));

    // The old folder is in Trash.
    await move(ids[3], ids[0]);
    await app.service.deleteMany([parent]);
    await expectLater(history.undo(), throwsA(isA<Exception>()));
    await app.service.restoreMany([parent]);

    // Something was put into a new folder.
    final made = await history.track(
      UndoKind.newFolder,
      () => app.service.createFolder(null, 'Made'),
      created: (id) => [id],
    );
    await app.service.importFile(made, 'in.txt', utf8.encode('in'));
    await expectLater(history.undo(), throwsA(isA<Exception>()));
    expect(await names(app, null), contains('Made'));
    await stopUi(tester);
  }, variant: mac);

  testWidgets('undone changes reach other devices as changes of their own',
      (tester) async {
    final (app, _, ids) = await open(tester);
    final history = container(tester).read(undoHistoryProvider);
    await history.track(
      UndoKind.trash,
      ids: [ids[2]],
      () => app.service.deleteMany([ids[2]]),
    );
    await history.undo();
    await history.track(
      UndoKind.rename,
      ids: [ids[2]],
      () => app.service.rename(ids[2], 'z.txt'),
    );
    await history.undo();
    final kinds = [
      for (final op in await app.service.nodeHistory(ids[2])) op.kind,
    ];
    expect(kinds.skip(kinds.length - 4), [
      OpKind.deleteTombstone,
      OpKind.restore,
      OpKind.rename,
      OpKind.rename,
    ]);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('while typing, Undo and Paste are about the text',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    await click(tester, tile(ids[2]));
    await press(tester, LogicalKeyboardKey.backspace);
    await press(tester, LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(menuItem(tester, 'Undo').label, 'Undo');
    menuItem(tester, 'Undo').onSelected!();
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), isNot(contains('c.txt')));
    await stopUi(tester);
  }, variant: mac);

  testWidgets('deleting in the viewer can be undone in the file list',
      (tester) async {
    final (app, parent, ids) = await open(tester);
    await tester.tap(tile(ids[2]), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(tile(ids[2]), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.tap(key('viewer-more'));
    await tester.pumpAndSettle();
    await tester.tap(key('viewer-action-delete'));
    await tester.pumpAndSettle();
    expect(key('viewer-delete-confirm'), findsNothing);
    expect(await names(app, parent), isNot(contains('c.txt')));
    await press(tester, LogicalKeyboardKey.keyZ);
    expect(await names(app, parent), contains('c.txt'));
    await stopUi(tester);
  }, variant: mac);
}
