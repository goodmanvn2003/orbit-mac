import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/l10n/gen/app_localizations.dart';
import 'package:orbit/onboarding/onboarding_screen.dart';
import 'package:orbit/onboarding/telegram_signin_screen.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/vault_environment.dart';
import 'package:orbit/vault/vault_location.dart';

import 'bootstrap_harness.dart';
import 'sqlcipher_host.dart';

class _PickedLocation implements VaultLocation {
  @override
  Future<Directory?> choose({
    required String message,
    required String button,
  }) async =>
      Directory('/picked');

  @override
  Future<Directory?> resolve() async => Directory('/picked');

  @override
  Future<void> clear() async {}
}

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<(InMemoryTelegramCredentialStore, List<VaultSession>)> openCreate(
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final credentials = InMemoryTelegramCredentialStore();
    final created = <VaultSession>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(
          secretStore: InMemorySecretStore(),
          vaultLocation: _PickedLocation(),
          telegramCredentialStore: credentials,
          onVaultCreated: (session, _) => created.add(session),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('create-vault')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    return (credentials, created);
  }

  Switch syncSwitch(WidgetTester tester) => tester.widget<Switch>(
        find.descendant(
          of: find.byKey(const ValueKey('local-create-sync')),
          matching: find.byType(Switch),
        ),
      );

  testWidgets('sync is on by default and skipping sign-in still creates',
      (tester) async {
    final (credentials, created) = await openCreate(tester);
    expect(syncSwitch(tester).value, isTrue);

    await tester.tap(find.byKey(const ValueKey('local-create-vault')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TelegramSignInScreen), findsOneWidget);
    expect(created, isEmpty);

    Navigator.of(tester.element(find.byType(TelegramSignInScreen))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(created, hasLength(1));
    expect(await credentials.readBackend(), vaultBackendLocal);
    expect(await credentials.readPendingSync(), isTrue);
    expect(await credentials.readCredentials(), isNull);
  }, variant: mac);

  testWidgets('opting out creates the vault without asking for Telegram',
      (tester) async {
    final (credentials, created) = await openCreate(tester);
    await tester.tap(find.byKey(const ValueKey('local-create-sync')));
    await tester.pump();
    expect(syncSwitch(tester).value, isFalse);
    await tester.tap(find.byKey(const ValueKey('local-create-vault')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TelegramSignInScreen), findsNothing);
    expect(created, hasLength(1));
    expect(await credentials.readPendingSync(), isFalse);
  }, variant: mac);

  test('opening the new vault keeps the choice, and old vaults stay off',
      () async {
    for (final choice in [true, false]) {
      final credentials = InMemoryTelegramCredentialStore();
      await credentials.setPendingSync(choice);
      final env = await VaultEnvironment.open(
        support: tempSupport(),
        session: VaultSession.fromMasterKey(
          List<int>.generate(32, (i) => i + 1),
        ),
        credentialStore: credentials,
        intent: VaultOpenIntent.createNew,
      );
      expect(
        await env.db.getSetting(syncEnabledSettingKey),
        choice ? '1' : isNull,
      );
      expect(await credentials.readPendingSync(), isFalse);
      await env.close();
    }
  }, skip: (() {
    ensureHostSqlCipherForTests();
    return hostSqlCipherSkipReason;
  })());
}
