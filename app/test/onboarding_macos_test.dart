import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/vault/secret_store.dart';

import 'bootstrap_harness.dart';

// Its own file because the theme is cached per isolate and keeps the density
// of the first platform that builds it.
void main() {
  testWidgets('Mac welcome drops the artwork and keeps the slides usable',
      (tester) async {
    await pumpBootstrap(
      tester,
      store: InMemorySecretStore(),
      support: tempSupport(),
    );
    expect(find.byKey(const ValueKey('welcome-logo')), findsNothing);
    expect(find.byKey(const ValueKey('telegram-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome-copy-0')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp('2.*3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('welcome-copy-1')), findsOneWidget);
    await stopApp(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
