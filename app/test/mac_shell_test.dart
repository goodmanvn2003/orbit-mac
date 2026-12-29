import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/core_models/models.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/library/library_file_actions.dart';
import 'package:orbit/library/library_screen.dart';
import 'package:orbit/library/search_screen.dart';
import 'package:orbit/mac/mac_nav.dart';
import 'package:orbit/mac/mac_window.dart';
import 'package:orbit/main.dart';
import 'package:orbit/telegram_gateway/fake_gateway.dart';
import 'package:orbit/ui/format.dart';
import 'package:orbit/vault/remote_deletions.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  Finder key(String value) => find.byKey(ValueKey(value));

  Future<UiApp> start(
    WidgetTester tester, {
    double width = 1280,
    double height = 800,
  }) =>
      startUi(tester, width: width, height: height);

  Future<void> tap(WidgetTester tester, String value) async {
    await tester.tap(key(value));
    await tester.pumpAndSettle();
  }

  Future<void> doubleClick(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  String title(WidgetTester tester) =>
      tester.widget<Text>(key('mac-title')).data!;

  MacNav nav(WidgetTester tester) => ProviderScope.containerOf(
        tester.element(find.byType(OrbitApp)),
        listen: false,
      ).read(macNavProvider.notifier);

  testWidgets('sidebar opens every place beside it', (tester) async {
    await start(tester);
    expect(title(tester), 'Home');
    for (final (row, name) in [
      ('recent', 'Recent'),
      ('favorites', 'Favorites'),
      ('tags', 'Tags'),
      ('archive', 'Archive'),
      ('category-images', 'Images'),
      ('category-videos', 'Videos'),
      ('folders', 'Folders'),
      ('trash', 'Trash'),
      ('storage', 'Storage'),
      ('health', 'Health'),
      ('settings', 'Settings'),
      ('sync', 'Transfers'),
      ('home', 'Home'),
    ]) {
      final target = key('mac-sidebar-$row');
      if (row != 'sync') {
        await tester.scrollUntilVisible(
          target,
          40,
          scrollable: find.descendant(
            of: key('mac-sidebar'),
            matching: find.byType(Scrollable),
          ),
        );
      }
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(title(tester), name, reason: row);
      expect(key('mac-sidebar'), findsOneWidget);
      // The toolbar has the only back button and title.
      expect(find.byTooltip('Back'), findsOneWidget, reason: row);
      expect(tester.takeException(), isNull, reason: row);
    }
    await stopUi(tester);
  }, variant: mac);

  testWidgets('back and forward retrace folders and places', (tester) async {
    final app = await start(tester);
    final a = await app.service.createFolder(null, 'Trips');
    final b = await app.service.createFolder(a, 'Rome');
    await tester.pumpAndSettle();
    await tap(tester, 'mac-sidebar-folder-$a');
    expect(title(tester), 'Trips');
    await doubleClick(tester, find.text('Rome'));
    expect(title(tester), 'Rome');
    await tap(tester, 'mac-sidebar-trash');
    await tap(tester, 'mac-back');
    expect(title(tester), 'Rome');
    await tap(tester, 'mac-back');
    expect(title(tester), 'Trips');
    expect(find.text('Rome'), findsOneWidget);
    await tap(tester, 'mac-forward');
    expect(title(tester), 'Rome');

    // A folder deleted since is not shown again.
    await tap(tester, 'mac-sidebar-home');
    await app.service.delete(b);
    await tester.pumpAndSettle();
    await tap(tester, 'mac-back');
    expect(title(tester), 'Folders');
    await stopUi(tester);
  }, variant: mac);

  testWidgets('toolbar search keeps focus, opens folders, and clears',
      (tester) async {
    final app = await start(tester);
    await app.service.createFolder(null, 'Trips');
    await tester.pumpAndSettle();
    await tester.enterText(key('mac-search'), 'trip');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(title(tester), 'Search');
    expect(
      tester.widget<TextField>(key('mac-search')).focusNode!.hasFocus,
      isTrue,
    );
    final result = find.descendant(
      of: find.byType(SearchScreen),
      matching: find.textContaining('Trips', findRichText: true),
    );
    expect(result, findsOneWidget);
    await doubleClick(tester, result);
    expect(title(tester), 'Trips');
    expect(tester.widget<TextField>(key('mac-search')).controller!.text, '');

    await tap(tester, 'mac-back');
    expect(title(tester), 'Search');
    expect(
      tester.widget<TextField>(key('mac-search')).controller!.text,
      'trip',
    );
    await tester.tap(key('mac-search'));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(title(tester), 'Home');
    await stopUi(tester);
  }, variant: mac);

  testWidgets('toolbar view and sort settings are saved', (tester) async {
    final app = await start(tester);
    await app.service.createFolder(null, 'Trips');
    await tap(tester, 'mac-sidebar-folders');
    expect(find.byType(SliverGrid), findsNothing);
    await tap(tester, 'mac-view-toggle');
    expect(find.byType(SliverGrid), findsOneWidget);
    await tap(tester, 'library-sort-button');
    await tap(tester, 'library-sort-size');
    final saved = await app.db.select(app.db.settings).get();
    final view = jsonDecode(
      saved.firstWhere((row) => row.key == 'library_view_v1').value,
    ) as Map;
    expect(view['grid'], isTrue);
    expect(view['sortField'], 'size');
    await stopUi(tester);
  }, variant: mac);

  testWidgets('a new folder from the toolbar lands in the open folder',
      (tester) async {
    final app = await start(tester);
    final a = await app.service.createFolder(null, 'Trips');
    await tester.pumpAndSettle();
    await tap(tester, 'mac-sidebar-folder-$a');
    await tap(tester, 'mac-add');
    await tap(tester, 'mac-add-folder');
    await tester.enterText(find.byType(TextField).last, 'Rome');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final children = await app.db.childrenOf(a);
    expect(children.map((row) => row.name), ['Rome']);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('Trash shows its count in the sidebar', (tester) async {
    final app = await start(tester);
    final a = await app.service.createFolder(null, 'Trips');
    await app.service.createFolder(a, 'Rome');
    await tester.pumpAndSettle();
    final row = key('mac-sidebar-trash');
    expect(find.descendant(of: row, matching: find.text('1')), findsNothing);
    await app.service.delete(a);
    await tester.pumpAndSettle();
    expect(find.descendant(of: row, matching: find.text('1')), findsOneWidget);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('sidebar resizes within limits, hides, and is remembered',
      (tester) async {
    final app = await start(tester);
    double width() => tester.getSize(key('mac-sidebar')).width;
    expect(width(), 220);
    final contentLeft = tester.getTopLeft(find.byType(LibraryScreen)).dx;
    expect(contentLeft, 220);
    expect(
      tester.getTopRight(find.byType(LibraryScreen)).dx,
      1280,
      reason: 'content fills the window',
    );
    await tester.drag(
      key('mac-sidebar-resize'),
      const Offset(60, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(width(), closeTo(280, 5));
    await tester.drag(
      key('mac-sidebar-resize'),
      const Offset(500, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(width(), 320);
    await tap(tester, 'mac-toggle-sidebar');
    expect(key('mac-sidebar'), findsNothing);
    // Window buttons take the sidebar's place.
    expect(
      tester.getTopLeft(key('mac-toggle-sidebar')).dx,
      MacWindow.buttonsWidth,
    );
    final prefs = await MacSidebarPrefs.load(app.db);
    expect((prefs.width, prefs.hidden), (320, true));
    await stopUi(tester);
  }, variant: mac);

  testWidgets('narrow windows open the sidebar over the files', (tester) async {
    await start(tester, width: 640, height: 480);
    expect(key('mac-sidebar'), findsNothing);
    await tap(tester, 'mac-toggle-sidebar');
    expect(key('mac-sidebar'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(LibraryScreen)).dx, 0);
    await tap(tester, 'mac-sidebar-recent');
    expect(title(tester), 'Recent');
    expect(key('mac-sidebar'), findsNothing);
    await tap(tester, 'mac-toggle-sidebar');
    await tester.tapAt(const Offset(600, 300));
    await tester.pumpAndSettle();
    expect(key('mac-sidebar'), findsNothing);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('200 percent text fits at the smallest window', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await start(tester, width: 640, height: 480);
    await app.service.createFolder(null, 'A rather long folder name');
    await tester.pumpAndSettle();
    for (final place in MacPlace.values) {
      final path = [
        FolderCrumb(
          id: (await app.db.childrenOf(null)).first.id,
          name: 'A rather long folder name',
        ),
      ];
      nav(tester).go(
        switch (place) {
          MacPlace.folder => MacLocation.folder(path),
          MacPlace.category => const MacLocation.category(FileFilter.images),
          _ => MacLocation(place),
        },
      );
      await tester.pumpAndSettle();
      await tap(tester, 'mac-toggle-sidebar');
      expect(tester.takeException(), isNull, reason: place.name);
      await tap(tester, 'mac-toggle-sidebar');
    }
    await stopUi(tester);
  }, variant: mac);

  testWidgets('the title bar moves and zooms the window', (tester) async {
    final calls = <String>[];
    const channel = MethodChannel('orbit/window');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    await start(tester);
    Future<void> drag(Offset from) async {
      final gesture =
          await tester.startGesture(from, kind: PointerDeviceKind.mouse);
      await gesture.moveBy(const Offset(4, 0));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await drag(const Offset(150, 20));
    await drag(tester.getCenter(key('mac-title')));
    expect(calls, ['startDrag', 'startDrag']);

    calls.clear();
    await tap(tester, 'mac-sidebar-recent');
    await tap(tester, 'mac-back');
    await drag(tester.getCenter(key('mac-sidebar-recent')));
    await tester.enterText(key('mac-search'), 'some words');
    await drag(tester.getTopLeft(key('mac-search')) + const Offset(5, 5));
    expect(calls, isEmpty, reason: 'clicks and text selection do not drag');

    await tester.tapAt(const Offset(150, 20));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(const Offset(150, 20));
    await tester.pumpAndSettle();
    expect(calls, ['titleBarDoubleClick']);
    await stopUi(tester);
  }, variant: mac);

  for (final (where, gateway, idle, adding) in [
    ('on this Mac', null, 'Sync is off', 'Adding 1 file · 0%'),
    (
      'on Telegram',
      FakeGateway(),
      'Telegram backup connected',
      'Uploading 1 file · 0%'
    ),
  ]) {
    testWidgets('sidebar status is true for a vault $where', (tester) async {
      final jobs = StreamController<List<JobRow>>();
      addTearDown(jobs.close);
      final deletions = StreamController<RemoteDeletionStatus?>();
      addTearDown(deletions.close);
      await startUi(
        tester,
        width: 1280,
        height: 800,
        overrides: [
          transferJobsProvider.overrideWith((ref) => jobs.stream),
          remoteDeletionStatusProvider.overrideWith((ref) => deletions.stream),
          if (gateway != null)
            telegramGatewayProvider.overrideWithValue(gateway),
        ],
      );
      JobRow job(JobState state) => JobRow(
            id: 'a',
            kind: 'upload',
            state: state.index,
            payload: jsonEncode({
              'id': 'a',
              'nodeId': 'a',
              'uploadId': 'a',
              'name': 'a.txt',
              'size': 1000,
              'blockSize': 1000,
              'partBlockCount': 1,
              'totalBlocks': 1,
              'wrappedFileKey': '',
            }),
            attempts: 0,
            nextRunAt: 0,
            createdAt: 0,
            updatedAt: 0,
          );
      Finder status(String text) => find.descendant(
            of: key('mac-sidebar-sync'),
            matching: find.text(text),
          );
      expect(status(idle), findsOneWidget);
      jobs.add([job(JobState.active)]);
      // The bar keeps moving, so this never settles.
      await tester.pump();
      await tester.pump();
      expect(status(adding), findsOneWidget);

      final zip = ProviderScope.containerOf(
        tester.element(find.byType(OrbitApp)),
        listen: false,
      ).read(zipProgressProvider.notifier);
      zip.state = 0.4;
      await tester.pump();
      expect(status('Compressing…'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.descendant(
                of: key('mac-sidebar-sync'),
                matching: find.byType(LinearProgressIndicator),
              ),
            )
            .value,
        0.4,
      );
      zip.state = null;
      jobs.add([job(JobState.failed)]);
      await tester.pumpAndSettle();
      expect(status('Needs attention'), findsOneWidget);
      if (gateway != null) {
        jobs.add([]);
        deletions.add(
          const RemoteDeletionStatus(RemoteDeletionPhase.kept),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('kept on Telegram'), findsOneWidget);
        expect(tester.takeException(), isNull);
        deletions.add(
          const RemoteDeletionStatus(
            RemoteDeletionPhase.deleting,
            done: 1,
            total: 4,
          ),
        );
        await tester.pumpAndSettle();
        expect(status('Deleting from Telegram…'), findsOneWidget);
      }
      await stopUi(tester);
    }, variant: mac);
  }
}
