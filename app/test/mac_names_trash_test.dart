import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/library/undo_history.dart';
import 'package:orbit/mac/mac_commands.dart';
import 'package:orbit/mac/mac_drag.dart';
import 'package:orbit/mac/mac_nav.dart';
import 'package:orbit/main.dart';
import 'package:orbit/vault/vault_service.dart';
import 'package:orbit/viewer/viewer_screen.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  const meta = LogicalKeyboardKey.metaLeft;
  const enter = LogicalKeyboardKey.enter;
  const escape = LogicalKeyboardKey.escape;

  Finder key(String value) => find.byKey(ValueKey(value));
  Finder tile(String id) => key('mac-file-$id');

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
        tester.element(find.byType(OrbitApp)),
        listen: false,
      );

  Future<void> go(WidgetTester tester, MacLocation location) async {
    container(tester).read(macNavProvider.notifier).go(location);
    await tester.pumpAndSettle();
  }

  MacLocation folder(String id) =>
      MacLocation.folder([FolderCrumb(id: id, name: 'x')]);

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  Future<void> click(
    WidgetTester tester,
    Finder target, {
    LogicalKeyboardKey? holding,
  }) async {
    if (holding != null) await tester.sendKeyDownEvent(holding);
    await tap(tester, target);
    if (holding != null) await tester.sendKeyUpEvent(holding);
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> doubleClick(WidgetTester tester, Finder target) async {
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 80));
    await tap(tester, target);
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey pressed, {
    LogicalKeyboardKey? holding,
  }) async {
    if (holding != null) await tester.sendKeyDownEvent(holding);
    await tester.sendKeyEvent(pressed);
    if (holding != null) await tester.sendKeyUpEvent(holding);
    await tester.pumpAndSettle();
  }

  Future<String> file(UiApp app, String? parent, String name, String text) =>
      app.service.importFile(parent, name, utf8.encode(text));

  Future<List<String>> names(UiApp app, String? parent) async =>
      [for (final row in await app.db.childrenOf(parent)) row.name];

  /// What each name in [parent] holds, by size.
  Future<Map<String, int>> sizes(UiApp app, String? parent) async {
    final rows = await app.db.childrenOf(parent);
    final bytes = await app.db.subtreeSizes([for (final row in rows) row.id]);
    return {for (final row in rows) row.name: bytes[row.id]!};
  }

  Future<List<String>> trashNames(UiApp app) async =>
      [for (final node in await app.service.trash()) node.name];

  Future<UiApp> start(WidgetTester tester) =>
      startUi(tester, width: 1280, height: 800);

  Future<void> drop(
    WidgetTester tester,
    Set<String> ids,
    String? to, {
    bool copying = false,
  }) async {
    container(tester).read(macCommandsProvider).drop!(ids, MacDrop.folder(to),
        copying: copying);
    await tester.pumpAndSettle();
  }

  group('a taken name', () {
    testWidgets('can be kept, replaced, or skipped, and undone',
        (tester) async {
      final app = await start(tester);
      final a = await app.service.createFolder(null, 'a');
      final b = await app.service.createFolder(null, 'b');
      final moved = await file(app, a, 'n.txt', 'new');
      await file(app, b, 'n.txt', 'older');
      const original = {'n.txt': 5};

      await drop(tester, {moved}, b);
      expect(key('mac-clash'), findsOneWidget);
      // One item, so there is nothing to apply to all.
      expect(key('mac-clash-all'), findsNothing);
      expect(key('mac-clash-merge'), findsNothing);
      await tap(tester, key('mac-clash-cancel'));
      expect(await sizes(app, b), original);
      await drop(tester, {moved}, b);
      await tap(tester, key('mac-clash-skip'));
      expect(await sizes(app, b), original);
      expect(await names(app, a), ['n.txt']);

      // Return keeps both.
      await drop(tester, {moved}, b);
      await press(tester, enter);
      expect(await sizes(app, b), {'n.txt': 5, 'n (2).txt': 3});
      await press(tester, LogicalKeyboardKey.keyZ, holding: meta);
      expect(await sizes(app, b), original);

      await drop(tester, {moved}, b);
      await tap(tester, key('mac-clash-replace'));
      expect(await sizes(app, b), {'n.txt': 3});
      expect(await trashNames(app), ['n.txt']);
      await press(tester, LogicalKeyboardKey.keyZ, holding: meta);
      expect(await sizes(app, b), original);
      expect(await sizes(app, a), {'n.txt': 3});
      expect(await trashNames(app), isEmpty);

      await drop(tester, {moved}, b, copying: true);
      await tap(tester, key('mac-clash-replace'));
      expect(await sizes(app, a), {'n.txt': 3});
      expect(await sizes(app, b), {'n.txt': 3});
      await press(tester, LogicalKeyboardKey.keyZ, holding: meta);
      expect(await sizes(app, b), original);
      await stopUi(tester);
    }, variant: mac);

    testWidgets('gets one answer for all, and merging still asks for files',
        (tester) async {
      final app = await start(tester);
      final a = await app.service.createFolder(null, 'a');
      final b = await app.service.createFolder(null, 'b');
      final ids = <String>{};
      for (final parent in [a, b]) {
        final sub = await app.service.createFolder(parent, 'sub');
        final deep = await app.service.createFolder(sub, 'deep');
        await file(app, deep, 'same.txt', parent == a ? 'new' : 'older');
        await file(app, deep, parent == a ? 'a.txt' : 'b.txt', 'x');
        final top = await file(app, parent, 'top.txt', 'x');
        if (parent == a) ids.addAll([sub, top]);
      }
      await drop(tester, ids, b);
      await tap(tester, key('mac-clash-all'));
      await tap(tester, key('mac-clash-merge'));
      // top.txt cannot be merged.
      expect(find.textContaining('top.txt'), findsWidgets);
      await tap(tester, key('mac-clash-skip'));

      expect(await names(app, a), ['top.txt']);
      expect(await names(app, b), ['sub', 'top.txt']);
      final sub = (await app.db.childrenOf(b)).first.id;
      expect(await names(app, sub), ['deep']);
      final deep = (await app.db.childrenOf(sub)).single.id;
      const merged = ['a.txt', 'b.txt', 'same (2).txt', 'same.txt'];
      expect(await names(app, deep), merged);

      await press(tester, LogicalKeyboardKey.keyZ, holding: meta);
      expect(await names(app, deep), ['b.txt', 'same.txt']);
      expect(await names(app, a), ['sub', 'top.txt']);
      final old = (await app.db.childrenOf(a)).first.id;
      final oldDeep = (await app.db.childrenOf(old)).single.id;
      expect(await names(app, oldDeep), ['a.txt', 'same.txt']);
      expect(await trashNames(app), isEmpty);
      await container(tester).read(undoHistoryProvider).redo();
      expect(await names(app, deep), merged);
      await stopUi(tester);
    }, variant: mac);

    testWidgets('never loses anything when folders overlap', (tester) async {
      final app = await start(tester);
      // x/x/x, merged into its own grandparent's place.
      final outer = await app.service.createFolder(null, 'x');
      final middle = await app.service.createFolder(outer, 'x');
      final inner = await app.service.createFolder(middle, 'x');
      await file(app, inner, 'f.txt', 'x');
      await app.service.placeMany(
        [middle],
        null,
        copying: false,
        choices: {middle: ClashChoice.merge},
      );
      expect(await names(app, null), ['x']);
      final live = await app.db.childrenOf(outer);
      expect(live, hasLength(1));
      expect(await names(app, live.single.id), ['f.txt']);

      // Copying to where it is does not ask.
      final copy = await app.service.clashesIn([outer], null);
      expect(copy, isEmpty);
      // A folder still cannot go into itself, and nothing is half done.
      await expectLater(
        app.service.placeMany([outer], live.single.id, copying: false),
        throwsA(isA<VaultServiceException>()),
      );
      expect(await names(app, null), ['x']);
      await stopUi(tester);
    }, variant: mac);
  });

  group('renaming in place', () {
    Future<(UiApp, List<String>)> open(WidgetTester tester) async {
      final app = await start(tester);
      final parent = await app.service.createFolder(null, 'Trips');
      final ids = [
        await app.service.createFolder(parent, 'a.b'),
        await file(app, parent, 'c.txt', 'c'),
        await file(app, parent, 'd.txt', 'd'),
      ];
      await go(tester, folder(parent));
      return (app, [parent, ...ids]);
    }

    final field = key('mac-rename-field');
    TextField widget(WidgetTester tester) => tester.widget<TextField>(field);

    testWidgets('saves with Return, undoes, and cancels with Escape',
        (tester) async {
      final (app, ids) = await open(tester);
      await click(tester, tile(ids[2]));
      await press(tester, enter);
      expect(field, findsOneWidget);
      expect(key('rename-field'), findsNothing);
      final controller = widget(tester).controller!;
      expect(controller.selection.textInside(controller.text), 'c');
      await tester.enterText(field, 'new.txt');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(await names(app, ids[0]), ['a.b', 'd.txt', 'new.txt']);
      // The list has the keyboard again.
      await press(tester, LogicalKeyboardKey.keyZ, holding: meta);
      expect(await names(app, ids[0]), ['a.b', 'c.txt', 'd.txt']);

      await press(tester, enter);
      await tester.enterText(field, 'other.txt');
      await press(tester, escape);
      expect(field, findsNothing);
      expect(await names(app, ids[0]), ['a.b', 'c.txt', 'd.txt']);

      // A folder's dot is not an extension.
      await click(tester, tile(ids[1]));
      await press(tester, enter);
      final folderName = widget(tester).controller!;
      expect(folderName.selection.textInside(folderName.text), 'a.b');
      await press(tester, escape);
      await stopUi(tester);
    }, variant: mac);

    testWidgets('works from the menu, and clicking away saves', (tester) async {
      final (app, ids) = await open(tester);
      await click(tester, key('menu-${ids[2]}'));
      await tap(tester, key('mac-menu-rename'));
      expect(field, findsOneWidget);
      expect(widget(tester).focusNode!.hasFocus, isTrue);
      await tester.enterText(field, 'menu.txt');
      // Clicks in the field and its row neither open nor drag the file.
      await doubleClick(tester, field);
      expect(field, findsOneWidget);
      expect(find.byType(ViewerScreen), findsNothing);
      await click(tester, tile(ids[3]));
      expect(field, findsNothing);
      expect(await names(app, ids[0]), contains('menu.txt'));
      await stopUi(tester);
    }, variant: mac);

    testWidgets('works in the grid', (tester) async {
      final (app, ids) = await open(tester);
      await press(tester, LogicalKeyboardKey.digit1, holding: meta);
      await click(tester, tile(ids[2]));
      await press(tester, enter);
      await tester.enterText(field, 'grid.txt');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(await names(app, ids[0]), contains('grid.txt'));
      await stopUi(tester);
    }, variant: mac);

    testWidgets('asks about extensions and refuses taken names',
        (tester) async {
      final (app, ids) = await open(tester);
      Future<void> type(String name) async {
        await tester.enterText(field, name);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }

      await click(tester, tile(ids[2]));
      await press(tester, enter);
      await type('d.txt');
      expect(find.textContaining('already used'), findsOneWidget);
      expect(field, findsOneWidget);
      await type('e.pdf');
      expect(key('mac-rename-extension'), findsOneWidget);
      await press(tester, enter);
      expect(await names(app, ids[0]), contains('e.txt'));
      await press(tester, enter);
      await type('e.pdf');
      await tap(tester, key('mac-rename-extension-change'));
      expect(await names(app, ids[0]), contains('e.pdf'));
      await stopUi(tester);
    }, variant: mac);

    testWidgets('shows several new names before changing them', (tester) async {
      final (app, ids) = await open(tester);
      await file(app, ids[0], 'x d.txt', 'x');
      await tester.pumpAndSettle();
      await click(tester, tile(ids[3]));
      await click(tester, tile(ids[2]), holding: meta);
      await press(tester, enter);
      expect(key('mac-batch-rename'), findsOneWidget);
      FilledButton save() => tester.widget(key('mac-batch-save'));
      expect(save().onPressed, isNull);

      await tap(tester, key('mac-batch-add'));
      await tester.enterText(key('mac-batch-first'), 'x ');
      await tester.pumpAndSettle();
      // "x d.txt" is taken by a file that is not selected.
      expect(find.textContaining('already used'), findsOneWidget);
      expect(save().onPressed, isNull);

      await tap(tester, key('mac-batch-number'));
      await tester.enterText(key('mac-batch-first'), 'Trip');
      await tester.enterText(key('mac-batch-second'), '7');
      await tester.pumpAndSettle();
      expect(find.text('Trip 7.txt'), findsOneWidget);
      await tap(tester, key('mac-batch-save'));
      final rows = {
        for (final row in await app.db.childrenOf(ids[0])) row.id: row.name,
      };
      // In the order on screen, not the order of the clicks.
      expect(rows[ids[2]], 'Trip 7.txt');
      expect(rows[ids[3]], 'Trip 8.txt');
      await press(tester, LogicalKeyboardKey.keyZ, holding: meta);
      expect(await names(app, ids[0]), containsAll(['c.txt', 'd.txt']));
      await stopUi(tester);
    }, variant: mac);

    testWidgets('names can be swapped but not doubled', (tester) async {
      final (app, ids) = await open(tester);
      await app.service.renameMany({ids[2]: 'd.txt', ids[3]: 'c.txt'});
      expect((await app.db.nodeById(ids[2]))!.name, 'd.txt');
      await expectLater(
        app.service.renameMany({ids[1]: 'fine', ids[2]: 'c.txt'}),
        throwsA(isA<VaultServiceException>()),
      );
      expect(await names(app, ids[0]), ['a.b', 'c.txt', 'd.txt']);
      await stopUi(tester);
    }, variant: mac);
  });

  group('Trash', () {
    Future<(UiApp, Map<String, String>)> open(WidgetTester tester) async {
      final app = await start(tester);
      final ids = <String, String>{};
      ids['Trip'] = await app.service.createFolder(null, 'Trip');
      ids['Sub'] = await app.service.createFolder(ids['Trip'], 'Sub');
      ids['in'] = await file(app, ids['Sub'], 'in.txt', '12345');
      ids['big'] = await file(app, ids['Trip'], 'big.txt', '1234567890');
      ids['small'] = await file(app, null, 'small.txt', '1');
      await app.service.deleteMany([ids['Trip']!, ids['small']!]);
      await go(tester, const MacLocation(MacPlace.trash));
      return (app, ids);
    }

    Text count(WidgetTester tester) => tester.widget(key('trash-count'));
    double top(WidgetTester tester, String id) =>
        tester.getTopLeft(tile(id)).dy;

    testWidgets('shows sizes, searches, and sorts', (tester) async {
      final (app, ids) = await open(tester);
      expect(count(tester).data, '2 items · 16 B');
      expect(find.textContaining('Folder · 15 B'), findsOneWidget);
      await tap(tester, key('trash-sort'));
      await tap(tester, key('trash-sort-size'));
      expect(top(tester, ids['Trip']!), lessThan(top(tester, ids['small']!)));
      await tap(tester, key('trash-sort'));
      await tap(tester, key('trash-sort-name'));
      expect(top(tester, ids['small']!), lessThan(top(tester, ids['Trip']!)));
      final later = await file(app, null, 'zz.txt', '1');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await app.service.deleteMany([later]);
      await go(tester, const MacLocation(MacPlace.home));
      await go(tester, const MacLocation(MacPlace.trash));
      await tap(tester, key('trash-sort'));
      await tap(tester, key('trash-sort-date'));
      expect(top(tester, later), lessThan(top(tester, ids['small']!)));
      await tester.enterText(key('trash-search'), 'SMA');
      await tester.pumpAndSettle();
      expect(tile(ids['Trip']!), findsNothing);
      expect(count(tester).data, '1 item · 1 B');
      await tester.enterText(key('trash-search'), 'zzz');
      await tester.pumpAndSettle();
      expect(key('trash-none'), findsOneWidget);
      expect(key('trash-search'), findsOneWidget);
      await stopUi(tester);
    }, variant: mac);

    testWidgets('opens folders and restores one item to another place',
        (tester) async {
      final (app, ids) = await open(tester);
      final other = await app.service.createFolder(null, 'Other');
      await doubleClick(tester, find.text('Trip'));
      expect(tile(ids['big']!), findsOneWidget);
      expect(key('trash-empty'), findsNothing);
      await doubleClick(tester, find.text('Sub'));
      expect(tile(ids['in']!), findsOneWidget);
      await tap(tester, key('trash-crumb-${ids['Trip']}'));
      expect(tile(ids['big']!), findsOneWidget);

      await tap(tester, key('trash-restore-${ids['big']}'));
      expect(key('trash-restore-where'), findsOneWidget);
      await tap(tester, key('trash-restore-choose'));
      await tap(tester, key('mac-picker-$other'));
      await tap(tester, key('mac-picker-confirm'));
      expect(await names(app, other), ['big.txt']);
      expect(await trashNames(app), containsAll(['Trip', 'small.txt']));
      expect(tile(ids['big']!), findsNothing);
      await stopUi(tester);
    }, variant: mac);

    testWidgets('restores the folder too, or offers only another place',
        (tester) async {
      final (app, ids) = await open(tester);
      await app.service.restoreMany([ids['Trip']!]);
      await app.service.deleteMany([ids['in']!]);
      await app.service.deleteMany([ids['Trip']!]);
      await go(tester, const MacLocation(MacPlace.home));
      await go(tester, const MacLocation(MacPlace.trash));
      await doubleClick(tester, find.text('Trip'));
      await doubleClick(tester, find.text('Sub'));
      await tap(tester, key('trash-restore-${ids['in']}'));
      await tap(tester, key('trash-restore-folder'));
      expect(await names(app, null), ['Trip']);
      expect(await names(app, ids['Sub']), ['in.txt']);
      // The open folder left Trash, so its list goes back to the top.
      expect(key('trash-crumb-top'), findsNothing);
      expect(tile(ids['small']!), findsOneWidget);
      await tap(tester, key('trash-restore-${ids['small']}'));
      expect(key('trash-restore-where'), findsNothing);
      expect(await names(app, null), contains('small.txt'));
      await stopUi(tester);
    }, variant: mac);

    testWidgets('deletes one item in a folder after stating its size',
        (tester) async {
      final (app, ids) = await open(tester);
      await doubleClick(tester, find.text('Trip'));
      await tap(tester, key('trash-purge-${ids['big']}'));
      expect(find.textContaining('Total size: 10 B'), findsOneWidget);
      // Return cancels.
      await press(tester, enter);
      expect(await app.db.nodeById(ids['big']!), isNotNull);
      await tap(tester, key('trash-purge-${ids['big']}'));
      await tester.tap(key('trash-purge-confirm'));
      await tester.pump();
      // Deleting for good works on real files.
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(await app.db.nodeById(ids['big']!), isNull);
      expect(await app.db.nodeById(ids['in']!), isNotNull);
      expect(await trashNames(app), containsAll(['Trip', 'small.txt']));
      await stopUi(tester);
    }, variant: mac);
  });
}
