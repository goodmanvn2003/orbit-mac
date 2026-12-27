import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/l10n/l10n.dart';
import 'package:orbit/ui/locale_store.dart';
import 'package:orbit/vault/recovery_phrase.dart';

import 'ui_harness.dart';

Map<String, dynamic> _arb(String locale) {
  final file = File('lib/l10n/app_$locale.arb');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _placeholders(String message) {
  final pattern = RegExp(r'\{([a-zA-Z][a-zA-Z0-9_]*)(?:,|\})');
  // The words inside a device select are text, not placeholders.
  final plain = message.replaceAll(
    RegExp(r'\{device, select, mac\{[^}]*\} pc\{[^}]*\} other\{[^}]*\}\}'),
    '{device}',
  );
  return {for (final match in pattern.allMatches(plain)) match.group(1)!};
}

void main() {
  test('ARB files keep matching keys, placeholders, and non-empty values', () {
    final en = _arb('en');
    final translations = {
      for (final locale in ['es', 'vi', 'zh', 'zh_Hant', 'ja'])
        locale: _arb(locale),
    };
    final enKeys = en.keys.where((key) => !key.startsWith('@')).toSet();
    expect(enKeys, isNotEmpty);
    for (final MapEntry(key: locale, value: arb) in translations.entries) {
      expect(
        arb.keys.where((key) => !key.startsWith('@')).toSet(),
        enKeys,
        reason: locale,
      );
    }

    for (final key in enKeys) {
      final enText = en[key] as String;
      expect(enText.trim(), isNotEmpty, reason: 'en $key');
      final expected = _placeholders(enText);
      for (final MapEntry(key: locale, value: arb) in translations.entries) {
        final text = arb[key] as String;
        expect(text.trim(), isNotEmpty, reason: '$locale $key');
        expect(_placeholders(text), expected,
            reason: '$locale placeholders $key');
      }

      final metadata = en['@$key'];
      if (metadata is Map<String, dynamic>) {
        final placeholders =
            (metadata['placeholders'] as Map<String, dynamic>?)?.keys.toSet();
        if (placeholders != null) {
          expect(placeholders, expected, reason: 'metadata $key');
        }
      }
    }
  });

  test('recovery phrase words stay English BIP39 in every locale', () {
    final phrase = encodePhrase(Uint8List(32));
    expect(
      phrase,
      '${List.filled(23, 'abandon').join(' ')} art',
    );
    expect(decodePhrase(phrase), Uint8List(32));
  });

  test('locale resolution matches supported languages and falls back to en',
      () {
    const supported = AppLocalizations.supportedLocales;
    expect(resolveAppLocale(null, supported), const Locale('en'));
    expect(resolveAppLocale(const Locale('es'), supported), const Locale('es'));
    expect(resolveAppLocale(const Locale('vi', 'VN'), supported),
        const Locale('vi'));
    expect(resolveAppLocale(const Locale('ja', 'JP'), supported),
        const Locale('ja'));
    expect(resolveAppLocale(const Locale('hi', 'IN'), supported),
        const Locale('en'));

    const hant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    for (final region in ['TW', 'HK', 'MO']) {
      expect(resolveAppLocale(Locale('zh', region), supported), hant);
    }
    expect(resolveAppLocale(hant, supported), hant);
    for (final simplified in const [
      Locale('zh'),
      Locale('zh', 'CN'),
      Locale.fromSubtags(
          languageCode: 'zh', scriptCode: 'Hans', countryCode: 'HK'),
    ]) {
      expect(resolveAppLocale(simplified, supported), const Locale('zh'));
    }
    expect(resolveAppLocale(const Locale('fr'), supported), const Locale('en'));
    expect(resolveAppLocale(const Locale('en', 'GB'), supported),
        const Locale('en'));
  });

  testWidgets('bare MaterialApp falls back to English strings', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Text(context.l10n.tabLibrary),
          ),
        ),
      ),
    );
    expect(find.text('Library'), findsOneWidget);
  });

  testWidgets('settings switches the app between every language',
      (tester) async {
    final app = await startUi(tester);
    await openSettingsTab(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-language-nav')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('language-system')), findsOneWidget);
    expect(find.byKey(const ValueKey('language-en')), findsOneWidget);
    expect(find.byKey(const ValueKey('language-hi')), findsNothing);
    expect(await LocaleStore(app.db).load(), localeSystem);

    for (final (code, title, name) in const [
      ('es', 'Idioma', 'Español'),
      ('vi', 'Ngôn ngữ', 'Tiếng Việt'),
      ('zh', '语言', '简体中文'),
      ('zh_Hant', '語言', '繁體中文'),
      ('ja', '言語', '日本語'),
    ]) {
      final option = find.byKey(ValueKey('language-$code'));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(await LocaleStore(app.db).load(), code);
      expect(find.text(title), findsOneWidget, reason: code);
      expect(find.text(name), findsOneWidget, reason: code);
    }

    await tester.tap(find.byKey(const ValueKey('language-system')));
    await tester.pumpAndSettle();
    expect(await LocaleStore(app.db).load(), localeSystem);
    expect(find.text('Language'), findsOneWidget);
    await stopUi(tester);
  });
}
