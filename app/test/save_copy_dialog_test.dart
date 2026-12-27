import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/l10n/gen/app_localizations.dart';
import 'package:orbit/library/save_copy_dialog.dart';
import 'package:orbit/vault/vault_service.dart';

class _FakeService implements VaultService {
  final Completer<void> finish = Completer<void>();
  late void Function(int done, int total) report;

  @override
  Future<void> exportNodeToFile(
    String nodeId,
    File destination, {
    void Function(int done, int total)? onProgress,
    ExportCancellation? cancellation,
  }) {
    report = onProgress!;
    return cancellation!.guard(finish.future);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const mib = 1024 * 1024;
  final dialog = find.byKey(const ValueKey('save-copy-dialog'));

  Future<(Future<bool>, _FakeService)> start(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(),
      ),
    );
    final service = _FakeService();
    final result = exportWithProgress(
      tester.state<NavigatorState>(find.byType(Navigator)),
      service,
      'node',
      File('unused'),
    );
    await tester.pumpAndSettle();
    return (result, service);
  }

  testWidgets('shows how much is saved and closes when done', (tester) async {
    final (result, service) = await start(tester);
    service.report(256 * mib, 1024 * mib);
    await tester.pump();
    expect(find.text('256.0 MB of 1024.0 MB'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0.25,
    );
    service.finish.complete();
    expect(await result, isTrue);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('Cancel stops the export and closes', (tester) async {
    final (result, _) = await start(tester);
    expect(dialog, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('save-copy-cancel')));
    expect(await result, isFalse);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });
}
