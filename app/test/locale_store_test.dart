import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbit/db/database.dart';
import 'package:orbit/ui/locale_store.dart';

void main() {
  test('locale preference defaults to system and round trips every value',
      () async {
    final db = OrbitDatabase.memory();
    addTearDown(db.close);
    final store = LocaleStore(db);

    expect(await store.load(), localeSystem);
    expect(await store.watch().first, localeSystem);
    expect(decodeLocalePreference(null), localeSystem);
    expect(decodeLocalePreference('not-a-locale'), localeSystem);

    for (final value in supportedLocalePreferences) {
      await store.save(value);
      expect(await store.load(), value);
    }

    await store.save('en');
    expect(await store.load(), 'en');
    await store.save('es');
    expect(await store.watch().first, 'es');
    await store.save('vi');
    expect(await store.watch().first, 'vi');

    // Hindi was removed; a saved choice falls back to the device language.
    expect(decodeLocalePreference('hi'), localeSystem);
    expect(localeFromPreference(localeSystem), isNull);
    expect(localeFromPreference('ja'), const Locale('ja'));
    expect(
      localeFromPreference('zh_Hant'),
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    );

    await store.save('unsupported');
    expect(await store.load(), localeSystem);
  });

  test('watch emits when the saved locale changes', () async {
    final db = OrbitDatabase.memory();
    addTearDown(db.close);
    final store = LocaleStore(db);
    final seen = <String>[];
    final subscription = store.watch().listen(seen.add);
    addTearDown(subscription.cancel);

    await Future<void>.delayed(const Duration(milliseconds: 50));
    await store.save('es');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await store.save('vi');
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(seen.first, localeSystem);
    expect(seen.last, 'vi');
    expect(seen, contains('es'));
  });
}
