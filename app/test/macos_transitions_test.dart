import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/library/library_screen.dart';
import 'package:orbit/library/recent_screen.dart';
import 'package:orbit/main.dart';
import 'package:orbit/ui/theme.dart';

import 'ui_harness.dart';

void main() {
  testWidgets('Mac screens fade briefly instead of sliding', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: orbitTheme(),
        navigatorKey: navigator,
        home: const Scaffold(body: Text('First')),
      ),
    );
    final route = OrbitPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Second')),
    );
    navigator.currentState!.push(route);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.byType(SlideTransition), findsNothing);
    expect(tester.getTopLeft(find.text('Second')).dx, 0);
    await tester.pump(const Duration(milliseconds: 120));
    expect(route.animation!.isCompleted, isTrue);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('Mac sidebar switches at once and keeps tab state',
      (tester) async {
    await startUi(tester);
    final library = tester.element(find.byType(LibraryScreen));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(OrbitApp)),
      listen: false,
    );
    final restingDx = tester.getTopLeft(find.byType(LibraryScreen)).dx;

    container.read(selectedTabProvider.notifier).state = 1;
    await tester.pump();
    expect(find.byType(LibraryScreen), findsNothing);
    expect(tester.getTopLeft(find.byType(RecentScreen)).dx, restingDx);

    container.read(selectedTabProvider.notifier).state = 0;
    await tester.pump();
    expect(find.byType(RecentScreen), findsNothing);
    expect(tester.element(find.byType(LibraryScreen)), same(library));
    await stopUi(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
