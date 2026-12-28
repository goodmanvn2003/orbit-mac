import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/main.dart';
import 'package:orbit/security/app_lock_service.dart';
import 'package:orbit/settings/recovery_phrase_screen.dart';

import 'app_lock_test.dart' show FakeAppLockService;
import 'ui_harness.dart';

void main() {
  final show = find.byKey(const ValueKey('show-recovery-phrase'));
  final copy = find.byKey(const ValueKey('copy-recovery-phrase'));

  Future<FakeAppLockService> open(WidgetTester tester) async {
    final service = FakeAppLockService();
    await startUi(
      tester,
      width: 1000,
      height: 1000,
      overrides: [appLockServiceProvider.overrideWithValue(service)],
    );
    Navigator.of(tester.element(find.byType(Scaffold).first)).push(
      MaterialPageRoute<void>(builder: (_) => const RecoveryPhraseScreen()),
    );
    await tester.pumpAndSettle();
    return service;
  }

  testWidgets('a Mac confirms its owner every time the phrase is shown',
      (tester) async {
    final service = await open(tester);
    service.ownerConfirmed = false;
    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(copy, findsNothing);
    expect(find.byKey(const ValueKey('recovery-error')), findsOneWidget);

    service.ownerConfirmed = true;
    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(copy, findsOneWidget);
    expect(find.byKey(const ValueKey('recovery-error')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('hide-recovery-phrase')));
    await tester.pumpAndSettle();
    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(service.confirmReasons, List.filled(3, 'show your recovery phrase'));
    await stopUi(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the real Mac service asks macOS and refuses on errors',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final service = container.read(appLockServiceProvider);
    expect(service, isA<MacAppLockService>());
    const channel = MethodChannel('orbit/app_lock');
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'confirmOwner');
      return switch ((call.arguments as Map)['reason']) {
        'test' => true,
        'cancel' => false,
        _ => throw PlatformException(code: 'broken'),
      };
    });
    expect(await service.confirmOwner('test'), isTrue);
    expect(await service.confirmOwner('cancel'), isFalse);
    expect(await service.confirmOwner('error'), isFalse);
    expect(await service.isDeviceSecure(), isFalse);
  }, skip: !Platform.isMacOS);

  testWidgets('a phone shows the phrase as before', (tester) async {
    final service = await open(tester);
    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(copy, findsOneWidget);
    expect(service.confirmReasons, isEmpty);
    await stopUi(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
