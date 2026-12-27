import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/main.dart';
import 'package:orbit/vault/vault_service.dart';
import 'package:orbit/viewer/document_preview.dart';
import 'package:orbit/viewer/viewer_screen.dart';

import 'ui_harness.dart';

class _BigFileService implements VaultService {
  _BigFileService({this.size = maxBinaryPreviewBytes + 1, List<int>? head})
      : head = Uint8List.fromList(head ?? const [0, 1, 2]);

  final int size;
  final Uint8List head;
  var fullReads = 0;
  var headReads = 0;

  @override
  Future<int?> fileSize(String nodeId) async => size;

  @override
  Future<Uint8List> readFileHead(String nodeId) async {
    headReads++;
    return head;
  }

  @override
  Future<Uint8List> readFileBytes(String nodeId) async {
    fullReads++;
    return head;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final notice = find.text('This file is too big to preview');

  Future<void> open(WidgetTester tester, _BigFileService fake, String name) =>
      _open(tester, fake, name);

  testWidgets('a big binary file shows a notice and is not downloaded',
      (tester) async {
    final fake = _BigFileService();
    await open(tester, fake, 'disk.bin');
    expect(notice, findsOneWidget);
    expect(find.textContaining('10.0 MB'), findsOneWidget);
    expect(find.byKey(const ValueKey('viewer-too-big-save')), findsOneWidget);
    expect(fake.fullReads, 0);
    expect(fake.headReads, 0);
    await stopUi(tester);
  });

  testWidgets('a big file without an extension is judged by its first block',
      (tester) async {
    final binary = _BigFileService();
    await open(tester, binary, 'firmware');
    expect(notice, findsOneWidget);
    expect((binary.headReads, binary.fullReads), (1, 0));
    await stopUi(tester);
  });

  testWidgets('a big text file still opens', (tester) async {
    final text = _BigFileService(head: utf8.encode('hello'));
    await open(tester, text, 'README');
    expect(notice, findsNothing);
    expect(text.fullReads, 1);
    await stopUi(tester);
  });

  testWidgets('a small binary file still opens', (tester) async {
    final small = _BigFileService(size: 100);
    await open(tester, small, 'disk.bin');
    expect(notice, findsNothing);
    expect(small.fullReads, 1);
    await stopUi(tester);
  });

  test('documents and known text are never treated as binary', () async {
    Future<Uint8List> fail() => throw StateError('read');
    for (final name in ['a.docx', 'a.log', 'a.csv', '.env']) {
      expect(await isBinaryFile(name, fail), isFalse, reason: name);
    }
    for (final name in ['a.bin', 'a.dmg', 'a.exe']) {
      expect(await isBinaryFile(name, fail), isTrue, reason: name);
    }
  });
}

Future<void> _open(
  WidgetTester tester,
  _BigFileService fake,
  String name,
) async {
  await startUi(tester);
  // ignore: unawaited_futures
  tester.state<NavigatorState>(find.byType(Navigator).first).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ProviderScope(
            overrides: [vaultServiceProvider.overrideWithValue(fake)],
            child: ViewerScreen(nodeId: 'big', name: name),
          ),
        ),
      );
  await tester.pumpAndSettle();
}
