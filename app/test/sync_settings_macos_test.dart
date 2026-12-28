import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/main.dart';
import 'package:orbit/onboarding/telegram_signin_screen.dart';
import 'package:orbit/settings/settings_screen.dart';
import 'package:orbit/telegram_gateway/fake_gateway.dart';
import 'package:orbit/telegram_gateway/local_gateway.dart';
import 'package:orbit/vault/metadata_sync.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/telegram_sync.dart';
import 'package:orbit/vault/vault_environment.dart';

import 'ui_harness.dart';

void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  final toggle = find.byKey(const ValueKey('settings-sync-toggle'));

  Future<(UiApp, FakeGateway, InMemoryTelegramCredentialStore)> openBackup(
    WidgetTester tester, {
    bool signedIn = true,
  }) async {
    final telegram = FakeGateway();
    final metadata = InMemoryMetadataGateway();
    final credentials = InMemoryTelegramCredentialStore();
    if (signedIn) await credentials.saveCredentials(apiId: 1, apiHash: 'hash');
    final app = await startUi(
      tester,
      width: 1000,
      height: 1000,
      telegramCredentialStore: credentials,
      overrides: [
        telegramSyncProvider.overrideWith((ref) {
          final support = ref.watch(appDirectoryProvider);
          final engine = TelegramSyncEngine(
            db: ref.watch(databaseProvider),
            session: ref.watch(vaultSessionProvider)!,
            localGateway: ref.watch(telegramGatewayProvider) as LocalGateway,
            credentialStore: credentials,
            opener: ({
              required support,
              required session,
              required root,
              required credentials,
              required chatId,
            }) async =>
                TelegramGatewayBundle(
              gateway: telegram,
              buildMetadata: (_) => metadata,
            ),
            support: support,
            privateRoot: support,
            canRun: () async => true,
          );
          ref.onDispose(engine.dispose);
          return engine;
        }),
      ],
    );
    await app.service.importFile(null, 'a.txt', utf8.encode('hello'));
    Navigator.of(tester.element(find.byType(Scaffold).first)).push(
      MaterialPageRoute<void>(builder: (_) => const BackupSettingsScreen()),
    );
    await tester.pumpAndSettle();
    return (app, telegram, credentials);
  }

  testWidgets('sync turns on, pauses, and turns off keeping the copy',
      (tester) async {
    final (_, telegram, _) = await openBackup(tester);
    expect(tester.widget<Switch>(toggle).value, isFalse);
    expect(
        find.byKey(const ValueKey('settings-telegram-backup')), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(telegram.storedPartCount, 0);
    await tester.tap(find.byKey(const ValueKey('settings-sync-on-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Up to date'), findsOneWidget);
    expect(find.textContaining('Last synced'), findsOneWidget);
    expect(telegram.storedPartCount, 1);

    await tester.tap(find.byKey(const ValueKey('settings-sync-pause')));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-sync-resume')));
    await tester.pumpAndSettle();
    expect(find.text('Up to date'), findsOneWidget);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-sync-off-keep')));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, isFalse);
    expect(telegram.storedPartCount, 1);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('deleting the Telegram copy asks twice', (tester) async {
    final (_, telegram, _) = await openBackup(tester);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-sync-on-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-sync-off-delete')));
    await tester.pumpAndSettle();
    expect(telegram.storedPartCount, 1);
    await tester
        .tap(find.byKey(const ValueKey('settings-sync-delete-confirm')));
    await tester.pumpAndSettle();
    expect(telegram.storedPartCount, 0);
    expect(
        find.byKey(const ValueKey('settings-sync-delete-copy')), findsNothing);
    await stopUi(tester);
  }, variant: mac);

  testWidgets('a vault that skipped sign-in warns and offers to connect',
      (tester) async {
    final (_, telegram, _) = await openBackup(tester, signedIn: false);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BackupSettingsScreen)),
    );
    await container.read(telegramSyncProvider)!.setEnabled(true);
    await tester.pumpAndSettle();
    expect(find.text('Telegram not connected'), findsOneWidget);
    expect(
        find.textContaining('Until the first sync finishes'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-sync-connect')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TelegramSignInScreen), findsOneWidget);
    expect(telegram.storedPartCount, 0);
    Navigator.of(tester.element(find.byType(TelegramSignInScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Telegram not connected'), findsOneWidget);
    await stopUi(tester);
  }, variant: mac);
}
