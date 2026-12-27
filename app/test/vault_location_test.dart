import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/l10n/l10n.dart';
import 'package:orbit/onboarding/onboarding_screen.dart';
import 'package:orbit/vault/recovery_phrase.dart';
import 'package:orbit/vault/secret_store.dart';
import 'package:orbit/vault/vault_environment.dart';
import 'package:orbit/vault/vault_location.dart';
import 'package:path/path.dart' as p;

import 'bootstrap_harness.dart';
import 'sqlcipher_host.dart';

class _FakeLocation implements VaultLocation {
  _FakeLocation(this.picked);

  final Directory? picked;
  var asked = 0;

  @override
  Future<Directory?> choose({
    required String message,
    required String button,
  }) async {
    asked++;
    return picked;
  }

  @override
  Future<Directory?> resolve() async => picked;

  @override
  Future<void> clear() async {}
}

void main() {
  final key = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));

  Future<(InMemorySecretStore, _FakeLocation, List<VaultSession>)> restore(
    WidgetTester tester,
    Directory? picked,
  ) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = InMemorySecretStore();
    final location = _FakeLocation(picked);
    final created = <VaultSession>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(
          secretStore: store,
          vaultLocation: location,
          telegramCredentialStore: InMemoryTelegramCredentialStore(),
          onVaultCreated: (session, _) => created.add(session),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('restore-instead')));
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField).first, encodePhrase(key));
    await tester.pump();
    final button = find.byKey(const ValueKey('restore-vault-submit'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump(const Duration(seconds: 1));
    return (store, location, created);
  }

  testWidgets('cancelling the folder picker saves no key', (tester) async {
    final (store, location, created) = await restore(tester, null);
    expect(location.asked, 1);
    expect(await store.exists(), isFalse);
    expect(created, isEmpty);
    expect(find.byKey(const ValueKey('restore-error')), findsNothing);
  });

  testWidgets('picking a folder saves the key and continues', (tester) async {
    final (store, location, created) =
        await restore(tester, Directory('/picked'));
    expect(location.asked, 1);
    expect(await store.exists(), isTrue);
    expect(created, hasLength(1));
  });

  test('vault data goes in the picked folder and reopens from it', () async {
    ensureHostSqlCipherForTests();
    final support = tempSupport();
    final vaults = tempSupport();
    final session = VaultSession.fromMasterKey(key);
    final expected = p.join(vaults.path, session.vaultId);

    final env = await VaultEnvironment.open(
      support: support,
      session: session,
      intent: VaultOpenIntent.createNew,
      vaultsDirectory: vaults,
    );
    expect(env.root.path, expected);
    await env.db.setSetting('probe', 'kept');
    await env.close();
    expect(File(p.join(expected, 'orbit.sqlite')).existsSync(), isTrue);
    expect(
      File(p.join(support.path, 'orbit', session.vaultId, 'orbit.sqlite'))
          .existsSync(),
      isFalse,
    );

    final again = await VaultEnvironment.open(
      support: support,
      session: session,
      vaultsDirectory: vaults,
    );
    expect(await again.db.getSetting('probe'), 'kept');
    await again.close();
  });

  test('reopening without the vault folder fails and creates nothing',
      () async {
    ensureHostSqlCipherForTests();
    final vaults = tempSupport();
    await expectLater(
      VaultEnvironment.open(
        support: tempSupport(),
        session: VaultSession.fromMasterKey(key),
        vaultsDirectory: vaults,
      ),
      throwsA(isA<VaultFolderMissingException>()),
    );
    expect(vaults.listSync(), isEmpty);
  });

  test('an unreachable folder is an error, not a missing choice', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel(vaultLocationChannelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    messenger.setMockMethodCallHandler(channel, (_) async => null);
    expect(await const MacVaultLocation().resolve(), isNull);

    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'folder_missing'),
    );
    await expectLater(
      const MacVaultLocation().resolve(),
      throwsA(isA<VaultFolderMissingException>()),
    );
  });
}
