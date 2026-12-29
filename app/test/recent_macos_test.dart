import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/main.dart';
import 'package:orbit/ui/tokens.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('Mac Recent leaves its title and actions to the toolbar',
      (tester) async {
    final app = await startUi(
      tester,
      width: 1280,
      height: 800,
      overrides: [selectedTabProvider.overrideWith((ref) => 1)],
    );
    final title = find.byKey(const ValueKey('mac-title'));
    expect(tester.widget<Text>(title).data, 'Recent');
    expect(find.byKey(const ValueKey('recent-title')), findsNothing);
    expect(find.byKey(const ValueKey('recent-back-home')), findsNothing);

    final id = await app.service.importFile(null, 'a.txt', utf8.encode('a'));
    await tester.pumpAndSettle();
    final file = find.byKey(ValueKey('recent-file-$id'));
    // Lined up with the sidebar edge, and square tiles until list is chosen.
    expect(tester.getTopLeft(file).dx, 220 + OrbitSpacing.page);
    final tile = tester.getSize(file);
    expect(tile.width, closeTo(tile.height, 1));
    await tester.tap(find.byKey(const ValueKey('mac-view-toggle')));
    await tester.pumpAndSettle();
    expect(tester.getSize(file).width, greaterThan(tile.width * 2));
    await stopUi(tester);
  }, variant: mac);
}
