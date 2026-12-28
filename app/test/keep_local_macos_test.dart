import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/main.dart';
import 'package:orbit/settings/settings_screen.dart';
import 'package:orbit/telegram_gateway/fake_gateway.dart';
import 'package:orbit/vault/metadata_sync.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/vault_environment.dart';

import 'ui_harness.dart';

class _Telegram extends FakeGateway {
  Completer<void>? hold;

  @override
  Future<Uint8List> downloadRange(String id, int offset, int limit) async {
    await hold?.future;
    return super.downloadRange(id, offset, limit);
  }
}

void main() {
  final button = find.byKey(const ValueKey('settings-keep-local'));
  final confirm = find.byKey(const ValueKey('settings-keep-local-confirm'));

  Future<(UiApp, List<String>, _Telegram)> openBackup(
      WidgetTester tester) async {
    final credentials = InMemoryTelegramCredentialStore();
    final telegram = _Telegram();
    await credentials.saveCredentials(
      apiId: 1,
      apiHash: 'hash',
      chatId: telegram.chatId,
      backend: vaultBackendTelegram,
    );
    final reopened = <String>[];
    final app = await startUi(
      tester,
      width: 1000,
      height: 1000,
      telegramCredentialStore: credentials,
      overrides: [
        telegramGatewayProvider.overrideWithValue(telegram),
        metadataGatewayProvider.overrideWithValue(InMemoryMetadataGateway()),
        vaultRootProvider
            .overrideWith((ref) => ref.watch(appDirectoryProvider)),
        vaultReopenProvider.overrideWithValue(() async => reopened.add('yes')),
      ],
    );
    await app.service.importFile(null, 'a.txt', utf8.encode('hello'));
    Navigator.of(tester.element(find.byType(Scaffold).first)).push(
      MaterialPageRoute<void>(builder: (_) => const BackupSettingsScreen()),
    );
    await tester.pumpAndSettle();
    return (app, reopened, telegram);
  }

  testWidgets('a Telegram vault moves to this Mac after confirming',
      (tester) async {
    final (app, reopened, _) = await openBackup(tester);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.textContaining('this Mac'), findsWidgets);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(reopened, isEmpty);
    expect(await app.db.getSetting(mainCopyLocalSettingKey), isNull);

    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(reopened, ['yes']);
    expect(await app.db.getSetting(mainCopyLocalSettingKey), '1');
    expect(await app.db.getSetting(syncEnabledSettingKey), '1');
    await stopUi(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('Stop leaves the vault as it was', (tester) async {
    final (app, reopened, telegram) = await openBackup(tester);
    telegram.hold = Completer<void>();
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('0 of 1 encrypted parts'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-keep-local-stop')));
    telegram.hold!.complete();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settings-keep-local-progress')),
      findsNothing,
    );
    expect(
      find.text('Download stopped. Your vault is unchanged.'),
      findsOneWidget,
    );
    expect(reopened, isEmpty);
    expect(await app.db.getSetting(mainCopyLocalSettingKey), isNull);
    expect(button, findsOneWidget);
    await stopUi(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('phones do not offer it', (tester) async {
    await openBackup(tester);
    expect(button, findsNothing);
    await stopUi(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
