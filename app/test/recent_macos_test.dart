import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/main.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('Mac Recent keeps the title and actions on one line',
      (tester) async {
    final app = await startUi(
      tester,
      width: 1280,
      height: 800,
      overrides: [selectedTabProvider.overrideWith((ref) => 1)],
    );
    final title = find.byKey(const ValueKey('recent-title'));
    final transfers = find.byKey(const ValueKey('open-transfers'));
    expect(title, findsOneWidget);
    expect(
      tester.getCenter(title).dy,
      closeTo(tester.getCenter(transfers).dy, 2),
    );
    expect(tester.getTopLeft(title).dy, lessThan(60));
    expect(find.byKey(const ValueKey('recent-back-home')), findsNothing);

    final id = await app.service.importFile(null, 'a.txt', utf8.encode('a'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ValueKey('recent-file-$id'))).dx,
      closeTo(tester.getTopLeft(title).dx, 1),
    );
    await stopUi(tester);
  }, variant: mac);

  testWidgets('narrow Mac window keeps a way back to Library', (tester) async {
    await startUi(
      tester,
      width: 660,
      height: 600,
      overrides: [selectedTabProvider.overrideWith((ref) => 1)],
    );
    await tester.tap(find.byKey(const ValueKey('recent-back-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recent-title')), findsNothing);
    await stopUi(tester);
  }, variant: mac);
}
