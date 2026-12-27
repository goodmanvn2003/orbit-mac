import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/l10n/gen/app_localizations.dart';
import 'package:orbit/onboarding/telegram_signin_screen.dart';

import 'telegram_signin_harness.dart';

void main() {
  for (final size in const [Size(1280, 800), Size(640, 480)]) {
    testWidgets('Mac sign-in fits a ${size.width.toInt()} wide window',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final harness = TelegramSignInHarness();
      addTearDown(harness.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TelegramSignInScreen(
            credentialStore: harness.credentials,
            authFactory: harness.authFactory,
            transportFactory: harness.transportFactory,
            supportDirectory: harness.support,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      // An overflow in the column paints over the button and throws here.
      expect(tester.takeException(), isNull);
      final submit = find.byKey(const ValueKey('telegram-credentials-submit'));
      await tester.ensureVisible(submit);
      await tester.pump();
      expect(submit.hitTestable(), findsOneWidget);
      expect(tester.getSize(submit).width, lessThanOrEqualTo(520));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
