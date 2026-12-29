import 'dart:convert';
import 'dart:ui' show PointerDeviceKind, SemanticsAction;

import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/library/node_history_screen.dart';
import 'package:orbit/mac/mac_commands.dart';
import 'package:orbit/mac/mac_nav.dart';
import 'package:orbit/mac/mac_shortcuts.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/main.dart';
import 'package:orbit/vault/metadata_sync.dart';
import 'package:orbit/ui/format.dart';
import 'package:orbit/viewer/viewer_screen.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  Finder key(String value) => find.byKey(ValueKey(value));
  Finder tile(String id) => key('mac-file-$id');

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
        tester.element(find.byType(OrbitApp)),
        listen: false,
      );

  Set<String> selected(WidgetTester tester) =>
      container(tester).read(macCommandsProvider).files.value?.selected ?? {};

  Future<void> go(WidgetTester tester, MacLocation location) async {
    container(tester).read(macNavProvider.notifier).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> click(
    WidgetTester tester,
    Finder target, {
    LogicalKeyboardKey? holding,
    int buttons = 1,
  }) async {
    if (holding != null) await tester.sendKeyDownEvent(holding);
    await tester.tap(target, buttons: buttons, kind: PointerDeviceKind.mouse);
    if (holding != null) await tester.sendKeyUpEvent(holding);
    await tester.pumpAndSettle();
    // Past the double-click time.
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> doubleClick(WidgetTester tester, Finder target) async {
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(target, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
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

  const meta = LogicalKeyboardKey.metaLeft;
  const shift = LogicalKeyboardKey.shiftLeft;

  /// Four folders and two files inside a folder that is open.
  Future<(UiApp, String, List<String>)> openFolder(
    WidgetTester tester, {
    double height = 800,
  }) async {
    final app = await startUi(tester, width: 1280, height: height);
    final parent = await app.service.createFolder(null, 'Trips');
    final ids = <String>[
      for (final name in ['a', 'b', 'c', 'd'])
        await app.service.createFolder(parent, name),
    ];
    for (final name in ['e.txt', 'f.zip']) {
      ids.add(
        await app.service.importFile(parent, name, utf8.encode(name)),
      );
    }
    await go(
      tester,
      MacLocation.folder([FolderCrumb(id: parent, name: 'Trips')]),
    );
    return (app, parent, ids);
  }

  PlatformMenuItem menuItem(WidgetTester tester, String label) {
    final bar = tester.widget<PlatformMenuBar>(find.byType(PlatformMenuBar));
    return [
      for (final menu in bar.menus.cast<PlatformMenu>())
        for (final group in menu.menus.cast<PlatformMenuItemGroup>())
          ...group.members,
    ].firstWhere((item) => item.label == label);
  }

  testWidgets('click, Command-click, and Shift-click select without a mode',
      (tester) async {
    final (_, _, ids) = await openFolder(tester);
    expect(selected(tester), isEmpty);
    await click(tester, tile(ids[1]));
    expect(selected(tester), {ids[1]});
    expect(key('mac-title'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(key('selection-close'), findsNothing);

    await click(tester, tile(ids[3]), holding: shift);
    expect(selected(tester), {ids[1], ids[2], ids[3]});
    expect(find.text('3 selected'), findsOneWidget);
    // The range starts at the first click, in either direction.
    await click(tester, tile(ids[0]), holding: shift);
    expect(selected(tester), {ids[0], ids[1]});
    await click(tester, tile(ids[4]), holding: meta);
    expect(selected(tester), {ids[0], ids[1], ids[4]});
    await click(tester, tile(ids[1]), holding: meta);
    expect(selected(tester), {ids[0], ids[4]});
    await click(tester, tile(ids[0]));
    expect(selected(tester), {ids[0]});

    // Empty space clears it.
    await tester.tapAt(const Offset(700, 760), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(selected(tester), isEmpty);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('double-click opens, slow clicks do not', (tester) async {
    final (_, _, ids) = await openFolder(tester);
    await click(tester, tile(ids[0]));
    await click(tester, tile(ids[0]));
    expect(tester.widget<Text>(key('mac-title')).data, 'Trips');
    await doubleClick(tester, tile(ids[4]));
    expect(find.byType(ViewerScreen), findsOneWidget);
    // Nothing behind the viewer reacts to the menu bar.
    expect(menuItem(tester, 'Move to Trash').onSelected, isNull);
    expect(menuItem(tester, 'Select all').onSelected, isNull);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(menuItem(tester, 'Move to Trash').onSelected, isNotNull);
    await doubleClick(tester, tile(ids[0]));
    expect(tester.widget<Text>(key('mac-title')).data, 'a');
    expect(selected(tester), isEmpty);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('VoiceOver selects with the first press and opens with the next',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final (_, _, ids) = await openFolder(tester);
    Future<void> activate() async {
      final node = tester.getSemantics(find.text('e.txt'));
      node.owner!.performAction(node.id, SemanticsAction.tap);
      await tester.pumpAndSettle();
    }

    await activate();
    expect(selected(tester), {ids[4]});
    expect(find.byType(ViewerScreen), findsNothing);
    await activate();
    expect(find.byType(ViewerScreen), findsOneWidget);
    semantics.dispose();
    await stopUi(tester);
  }, variant: mac);

  testWidgets('the selection survives sorting and views, not a new place',
      (tester) async {
    final (_, _, ids) = await openFolder(tester);
    await click(tester, tile(ids[0]));
    await click(tester, tile(ids[4]), holding: meta);
    await press(tester, LogicalKeyboardKey.digit1, holding: meta);
    expect(find.byType(SliverGrid), findsOneWidget);
    expect(selected(tester), {ids[0], ids[4]});
    await tester.tap(key('library-sort-button'));
    await tester.pumpAndSettle();
    await tester.tap(key('library-sort-date'));
    await tester.pumpAndSettle();
    expect(selected(tester), {ids[0], ids[4]});
    await go(tester, const MacLocation(MacPlace.folders));
    expect(selected(tester), isEmpty);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('arrow keys, Return, and Escape work in a list', (tester) async {
    final (_, _, ids) = await openFolder(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selected(tester), {ids[0]});
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown, holding: shift);
    expect(selected(tester), {ids[1], ids[2]});
    await press(tester, LogicalKeyboardKey.arrowUp, holding: shift);
    await press(tester, LogicalKeyboardKey.arrowUp, holding: shift);
    expect(selected(tester), {ids[0], ids[1]});
    await press(tester, LogicalKeyboardKey.escape);
    expect(selected(tester), isEmpty);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selected(tester), {ids.last});
    await press(tester, LogicalKeyboardKey.enter);
    expect(key('rename-field'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.arrowDown, holding: meta);
    expect(find.byType(ViewerScreen), findsOneWidget);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('arrow keys follow rows and columns in a grid', (tester) async {
    final (_, _, ids) = await openFolder(tester);
    await press(tester, LogicalKeyboardKey.digit1, holding: meta);
    final columns = [
      for (final id in ids)
        if (tester.getTopLeft(tile(id)).dy ==
            tester.getTopLeft(tile(ids[0])).dy)
          id,
    ].length;
    expect(columns, lessThan(ids.length));
    await click(tester, tile(ids[0]));
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selected(tester), {ids[1]});
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selected(tester), {ids[columns]});
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selected(tester), {ids[0]});
    await stopUi(tester);
  }, variant: mac);

  testWidgets('Select all and ranges reach items that are not loaded',
      (tester) async {
    final app = await startUi(tester, width: 1280, height: 600);
    final parent = await app.service.createFolder(null, 'Many');
    final ids = <String>[];
    for (var i = 0; i < 450; i++) {
      ids.add(
        await app.service
            .createFolder(parent, 'f${i.toString().padLeft(3, '0')}'),
      );
    }
    await go(
      tester,
      MacLocation.folder([FolderCrumb(id: parent, name: 'Many')]),
    );
    await click(tester, tile(ids[0]));
    await press(tester, LogicalKeyboardKey.keyA, holding: meta);
    expect(selected(tester), ids.toSet());

    // Holding an arrow key keeps the selected row on screen.
    await click(tester, tile(ids[0]));
    for (var i = 0; i < 40; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(selected(tester), {ids[40]});
    final row = tester.getRect(tile(ids[40]));
    expect(row.top, greaterThanOrEqualTo(52));
    expect(row.bottom, lessThanOrEqualTo(600));
    await stopUi(tester);
  }, variant: mac);

  testWidgets('dragging a box from empty space selects what it touches',
      (tester) async {
    final (_, _, ids) = await openFolder(tester);
    final below = tester.getBottomLeft(tile(ids.last)) + const Offset(60, 40);
    final gesture =
        await tester.startGesture(below, kind: PointerDeviceKind.mouse);
    await gesture.moveBy(const Offset(10, -10));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(tile(ids[4])));
    await tester.pump();
    expect(key('mac-selection-box'), findsOneWidget);
    expect(selected(tester), {ids[4], ids[5]});
    await gesture.moveTo(tester.getCenter(tile(ids[5])));
    await tester.pump();
    expect(selected(tester), {ids[5]});
    await gesture.up();
    await tester.pumpAndSettle();
    expect(key('mac-selection-box'), findsNothing);
    expect(selected(tester), {ids[5]});

    // A drag that starts on a row is not a box.
    final onRow = await tester.startGesture(
      tester.getCenter(tile(ids[0])),
      kind: PointerDeviceKind.mouse,
    );
    await onRow.moveBy(const Offset(0, 200));
    await tester.pump();
    expect(key('mac-selection-box'), findsNothing);
    await onRow.up();
    await tester.pumpAndSettle();
    await stopUi(tester);
  }, variant: mac);

  testWidgets('right-click acts on the selection or the clicked item',
      (tester) async {
    final (app, parent, ids) = await openFolder(tester);
    await click(tester, tile(ids[0]));
    await click(tester, tile(ids[1]), holding: meta);
    await click(tester, tile(ids[1]), buttons: kSecondaryButton);
    expect(selected(tester), {ids[0], ids[1]});
    // Commands for one file are left out.
    expect(key('mac-menu-openWith'), findsNothing);
    expect(key('mac-menu-share'), findsNothing);
    await tester.tapAt(const Offset(5, 700));
    await tester.pumpAndSettle();

    await click(tester, tile(ids[5]), buttons: kSecondaryButton);
    expect(selected(tester), {ids[5]});
    expect(key('mac-menu-browseArchive'), findsOneWidget);
    await tester.tapAt(const Offset(5, 700));
    await tester.pumpAndSettle();

    await click(tester, key('menu-${ids[2]}'));
    expect(selected(tester), {ids[2]});
    expect(key('file-action-sheet'), findsNothing);
    await tester.tap(key('mac-menu-trash'));
    await tester.pumpAndSettle();
    await tester.tap(key('delete-confirm'));
    await tester.pumpAndSettle();
    expect(
      (await app.db.childrenOf(parent)).map((row) => row.id),
      isNot(contains(ids[2])),
    );
    expect(selected(tester), isEmpty);

    // Empty space offers what makes sense there.
    await tester.tapAt(
      const Offset(700, 640),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(key('mac-menu-newFolder'), findsOneWidget);
    expect(key('mac-menu-trash'), findsNothing);
    await tester.tapAt(const Offset(5, 700));
    await tester.pumpAndSettle();
    await stopUi(tester);
  }, variant: mac);

  testWidgets('the menu bar follows the selection and opens pages in place',
      (tester) async {
    final (_, _, ids) = await openFolder(tester);
    expect(menuItem(tester, 'Rename…').onSelected, isNull);
    expect(menuItem(tester, 'New folder').onSelected, isNotNull);
    await click(tester, tile(ids[0]));
    expect(menuItem(tester, 'Rename…').onSelected, isNotNull);
    expect(menuItem(tester, 'Open with…').onSelected, isNull);
    menuItem(tester, 'History').onSelected!();
    await tester.pumpAndSettle();
    expect(find.byType(NodeHistoryScreen), findsOneWidget);
    expect(key('mac-sidebar'), findsOneWidget);
    expect(menuItem(tester, 'Rename…').onSelected, isNull);
    menuItem(tester, 'Enclosing folder').onSelected!();
    await tester.pumpAndSettle();
    expect(find.byType(NodeHistoryScreen), findsNothing);
    expect(tester.widget<Text>(key('mac-title')).data, 'Folders');
    await stopUi(tester);
  }, variant: mac);

  testWidgets('typing keeps text shortcuts away from files', (tester) async {
    final (app, parent, ids) = await openFolder(tester);
    await click(tester, tile(ids[0]));
    await press(tester, LogicalKeyboardKey.keyF, holding: meta);
    final field = tester.widget<TextField>(key('mac-search'));
    expect(field.focusNode!.hasFocus, isTrue);
    await tester.enterText(key('mac-search'), 'e');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    menuItem(tester, 'Select all').onSelected!();
    await tester.pumpAndSettle();
    expect(field.controller!.selection.textInside('e'), 'e');
    expect(selected(tester), isEmpty);
    await press(tester, LogicalKeyboardKey.backspace, holding: meta);
    expect((await app.db.childrenOf(parent)).length, ids.length);
    expect(find.byType(AlertDialog), findsNothing);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('a folder and something inside it count as the folder',
      (tester) async {
    final app = await startUi(tester, width: 1280, height: 800);
    final outer = await app.service.createFolder(null, 'trip');
    final inner = await app.service.createFolder(outer, 'trip photos');
    await tester.pumpAndSettle();
    await tester.enterText(key('mac-search'), 'trip');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await click(tester, tile(outer));
    await click(tester, tile(inner), holding: meta);
    await press(tester, LogicalKeyboardKey.backspace, holding: meta);
    await tester.tap(key('delete-confirm'));
    await tester.pumpAndSettle();
    final rows = {
      for (final row in await app.db.nodeRowsByIds([outer, inner])) row.id: row,
    };
    expect(rows[outer]!.deletedPhysical, isNotNull);
    // Restoring the folder brings this back with it.
    expect(rows[inner]!.deletedPhysical, isNull);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('Recent, Categories, Favorites, Archive, and Trash select too',
      (tester) async {
    final app = await startUi(tester, width: 1280, height: 800);
    final a = await app.service.importFile(null, 'a.txt', utf8.encode('a'));
    final b = await app.service.importFile(null, 'b.txt', utf8.encode('b'));
    await tester.pumpAndSettle();
    for (final location in const [
      MacLocation(MacPlace.recent),
      MacLocation.category(FileFilter.documents),
    ]) {
      await go(tester, location);
      await click(tester, tile(a));
      await click(tester, tile(b), holding: meta);
      expect(selected(tester), {a, b}, reason: location.place.name);
      await doubleClick(tester, tile(b));
      expect(find.byType(ViewerScreen), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
    }

    await click(tester, tile(a));
    await click(tester, tile(b), holding: meta);
    menuItem(tester, 'Add to favorites').onSelected!();
    await tester.pumpAndSettle();
    await go(tester, const MacLocation(MacPlace.favorites));
    await press(tester, LogicalKeyboardKey.keyA, holding: meta);
    expect(selected(tester), {a, b});
    menuItem(tester, 'Remove from favorites').onSelected!();
    await tester.pumpAndSettle();
    expect(selected(tester), isEmpty);
    expect(key('favorites-empty'), findsOneWidget);

    await go(tester, const MacLocation(MacPlace.recent));
    await click(tester, tile(a));
    menuItem(tester, 'Move to Archive').onSelected!();
    await tester.pumpAndSettle();
    await go(tester, const MacLocation(MacPlace.archive));
    await click(tester, tile(a));
    menuItem(tester, 'Unarchive').onSelected!();
    await tester.pumpAndSettle();
    expect(await app.db.hiddenIds(), isEmpty);

    await app.service.deleteMany([a, b]);
    await go(tester, const MacLocation(MacPlace.trash));
    await click(tester, tile(a));
    expect(menuItem(tester, 'Restore').onSelected, isNotNull);
    menuItem(tester, 'Restore').onSelected!();
    await tester.pumpAndSettle();
    expect((await app.db.nodeById(a))!.deletedPhysical, isNull);
    expect((await app.db.nodeById(b))!.deletedPhysical, isNotNull);
    await click(tester, tile(b));
    menuItem(tester, 'Purge…').onSelected!();
    await tester.pumpAndSettle();
    expect(key('trash-batch-purge-dialog'), findsOneWidget);
    await tester.tap(key('trash-batch-purge-cancel'));
    await tester.pumpAndSettle();
    expect(await app.db.nodeById(b), isNotNull);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('shortcuts are listed in Help and beside right-click commands',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final (_, _, ids) = await openFolder(tester);
    await click(tester, tile(ids[0]), buttons: kSecondaryButton);
    final trash = key('mac-menu-trash');
    expect(
        find.descendant(of: trash, matching: find.text('⌘⌫')), findsOneWidget);
    await tester.tapAt(const Offset(5, 700));
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.slash, holding: meta);
    final page = key('mac-shortcuts');
    expect(page, findsOneWidget);
    // Every shortcut in the menus is on the page.
    for (final command in macShortcuts.keys) {
      expect(
        find.descendant(
          of: page,
          matching: find.textContaining(macShortcutText(command)!),
        ),
        findsWidgets,
        reason: command.name,
      );
    }
    expect(tester.takeException(), isNull);
    await press(tester, LogicalKeyboardKey.escape);
    expect(page, findsNothing);
    menuItem(tester, 'Keyboard shortcuts').onSelected!();
    await tester.pumpAndSettle();
    await tester.tap(key('mac-shortcuts-close'));
    await tester.pumpAndSettle();
    expect(page, findsNothing);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('Move to opens a compact folder tree', (tester) async {
    final (app, parent, ids) = await openFolder(tester);
    final other = await app.service.createFolder(null, 'Archive 2025');
    final deep = await app.service.createFolder(ids[1], 'deep');
    await tester.pumpAndSettle();
    await click(tester, tile(ids[0]));
    await click(tester, tile(ids[4]), holding: meta);
    menuItem(tester, 'Move to…').onSelected!();
    await tester.pumpAndSettle();
    expect(key('move-copy-picker'), findsNothing);
    expect(tester.getSize(key('mac-folder-picker')).width, lessThan(700));
    // It starts where the items are, where moving would do nothing.
    FilledButton confirm() =>
        tester.widget<FilledButton>(key('mac-picker-confirm'));
    expect(key('mac-picker-$parent'), findsOneWidget);
    expect(confirm().onPressed, isNull);

    // A moved folder cannot be its own destination.
    await tester.tap(key('mac-picker-toggle-$parent'));
    await tester.pumpAndSettle();
    expect(key('mac-picker-${ids[0]}'), findsNothing);
    expect(key('mac-picker-${ids[1]}'), findsOneWidget);

    // Down, open, down: all from the keyboard.
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(key('mac-picker-$deep'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    expect(key('mac-folder-picker'), findsNothing);
    expect(
      (await app.db.childrenOf(deep)).map((row) => row.id),
      unorderedEquals([ids[0], ids[4]]),
    );
    expect(await app.db.childrenOf(other), isEmpty);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('Copy to filters folders and makes a new one', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final (app, parent, ids) = await openFolder(tester);
    final deep = await app.service.createFolder(ids[1], 'deep');
    await tester.pumpAndSettle();
    await click(tester, tile(ids[4]));
    menuItem(tester, 'Copy to…').onSelected!();
    await tester.pumpAndSettle();
    // Copying next to the original is allowed.
    expect(
      tester.widget<FilledButton>(key('mac-picker-confirm')).onPressed,
      isNotNull,
    );
    await tester.enterText(key('mac-picker-filter'), 'EEP');
    await tester.pumpAndSettle();
    expect(key('mac-picker-$deep'), findsOneWidget);
    expect(key('mac-picker-$parent'), findsNothing);
    await tester.tap(key('mac-picker-new-folder'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Copies');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final made = (await app.db.childrenOf(deep)).single;
    expect(made.name, 'Copies');
    expect(key('mac-picker-${made.id}'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(key('mac-picker-confirm'));
    await tester.pumpAndSettle();
    expect((await app.db.childrenOf(made.id)).single.name, 'e.txt');
    expect((await app.db.childrenOf(parent)).length, ids.length);

    await click(tester, tile(ids[4]));
    menuItem(tester, 'Copy to…').onSelected!();
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.escape);
    expect(key('mac-folder-picker'), findsNothing);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('Details says where a file is stored and keeps up',
      (tester) async {
    final (app, _, ids) = await openFolder(tester);
    await click(tester, tile(ids[4]));
    menuItem(tester, 'Details').onSelected!();
    await tester.pumpAndSettle();
    expect(find.text('Only on this Mac'), findsOneWidget);
    final version = await app.db.currentVersionWithParts(ids[4]);
    await app.db.into(app.db.syncItems).insert(
          SyncItemsCompanion.insert(
            itemKey: syncItemKeyForVersion(version!.version.id),
            digest: 'x',
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('On Telegram'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await stopUi(tester);
  }, variant: mac);
}
