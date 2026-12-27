import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/l10n/l10n.dart';
import 'package:orbit/ui/format.dart';
import 'package:orbit/viewer/document_preview.dart';
import 'package:orbit/viewer/legacy_office.dart';

final _ja = lookupAppLocalizations(const Locale('ja'));
final _en = lookupAppLocalizations(const Locale('en'));

/// Every message literal passed to [constructor] in [path], with values filled
/// in where the source interpolates them.
Iterable<String> _messages(String path, String constructor) sync* {
  final source = File(path).readAsStringSync();
  final call = RegExp(
    '\\b$constructor\\(\\s*((?:(?:\'(?:[^\'\\\\\\n]|\\\\.)*\'|'
    '"(?:[^"\\\\\\n]|\\\\.)*")\\s*)+)',
  );
  final literal =
      RegExp('\'((?:[^\'\\\\\\n]|\\\\.)*)\'|"((?:[^"\\\\\\n]|\\\\.)*)"');
  for (final match in call.allMatches(source)) {
    yield literal
        .allMatches(match[1]!)
        .map((part) => part[1] ?? part[2]!)
        .join()
        .replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), '5')
        .replaceAll(r"\'", "'")
        .replaceAll(r'\"', '"');
  }
}

void main() {
  test('every message a service can show has a translation', () {
    const sources = {
      'lib/vault/vault_service.dart': 'VaultServiceException',
      'lib/transfers/transfer_queue.dart': 'VaultServiceException',
      'lib/library/archive_service.dart': 'FormatException',
      'lib/updates/update_service.dart': 'UpdateException',
    };
    for (final MapEntry(key: path, value: constructor) in sources.entries) {
      final messages = _messages(path, constructor).toSet();
      expect(messages, isNotEmpty, reason: path);
      for (final message in messages) {
        expect(
          localizeMessage(_ja, message),
          isNot(message),
          reason: '$path: add "$message" to lib/l10n/messages.dart',
        );
      }
    }
  });

  test('messages keep their values and unknown text is left alone', () {
    expect(
      localizeMessage(_ja, 'That file is larger than the 2 GiB limit.'),
      _ja.errorFileOverLimit('2 GiB'),
    );
    expect(
      localizeMessage(_ja, 'Telegram asked to wait 30s.'),
      _ja.transferFloodWait(30),
    );
    expect(
      localizeMessage(_ja, 'a: b.txt: Enter a name.'),
      'a: b.txt: ${_ja.errorEnterName}',
    );
    expect(localizeMessage(_ja, 'PHONE_NUMBER_BANNED'), 'PHONE_NUMBER_BANNED');
    expect(localizeMessage(_en, 'Enter a name.'), 'Enter a name.');
  });

  test('device wording names a phone, a Mac or a PC', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const expected = {
      TargetPlatform.android: 'Encrypted on this phone',
      TargetPlatform.macOS: 'Encrypted on this Mac',
      TargetPlatform.windows: 'Encrypted on this PC',
    };
    for (final MapEntry(key: platform, value: text) in expected.entries) {
      debugDefaultTargetPlatformOverride = platform;
      expect(_en.libraryEncryptedOnPhone(deviceKind), text);
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(_ja.libraryEncryptedOnPhone(deviceKind), contains('Mac'));
  });

  test('document previews use the chosen language', () {
    final empty = buildDocumentPreview('a.txt', Uint8List(0), l10n: _ja);
    expect(empty.message, _ja.previewFileEmpty);
    final svg = buildDocumentPreview(
      'a.svg',
      utf8.encode('<svg></svg>'),
      l10n: _ja,
    );
    expect(svg.notice, _ja.previewSvgSource);
    final legacy = readLegacyOffice('.doc', Uint8List(4), l10n: _ja);
    expect(legacy.message, _ja.previewNoTextLegacy);
    // The language does not carry over to the next preview.
    expect(
      buildDocumentPreview('a.txt', Uint8List(0)).message,
      'This file is empty.',
    );
  });

  test('dates follow the order each language uses', () {
    final day = DateTime(2024, 12, 13, 9, 5).millisecondsSinceEpoch;
    expect(formatFullDate(day, l10n: _en), '13 Dec 2024, 9:05');
    expect(formatFullDate(day, l10n: _ja), startsWith('2024年12月13日'));
  });
}
