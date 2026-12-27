import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbit/core_models/native_library.dart';
import 'package:orbit/telegram_gateway/tdlib_isolate_transport.dart';

// Runs the bundled TDLib inside the sandboxed Mac app:
//   flutter test integration_test/macos_tdlib_test.dart -d macos
// It stops before setTdlibParameters, so it never contacts Telegram.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('bundled TDLib starts, answers, and closes', (tester) async {
    await tester.runAsync(() async {
      final session = await TdlibIsolateSession.spawn();
      final updates = session.decodedUpdates.asBroadcastStream();
      final waiting = updates.firstWhere(
        (u) =>
            u['@type'] == 'updateAuthorizationState' &&
            (u['authorization_state'] as Map)['@type'] ==
                'authorizationStateWaitTdlibParameters',
      );
      expect(
        session.execute('{"@type":"getOption","name":"version"}'),
        contains('1.8.72'),
      );
      session.sendMap({'@type': 'getAuthorizationState'});
      await waiting.timeout(const Duration(seconds: 10));
      await session.close().timeout(const Duration(seconds: 10));
    });
  }, skip: !File(tdjsonLibraryPath).existsSync());
}
