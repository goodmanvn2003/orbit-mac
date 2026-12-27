import 'dart:ui';

import '../db/database.dart';

const String localeSettingsKey = 'locale_v1';
const String localeSystem = 'system';
const List<String> supportedLocalePreferences = [
  localeSystem,
  'en',
  'es',
  'vi',
  'zh',
  'zh_Hant',
  'ja',
];

String encodeLocalePreference(String value) =>
    supportedLocalePreferences.contains(value) ? value : localeSystem;

String decodeLocalePreference(String? value) =>
    encodeLocalePreference(value ?? localeSystem);

/// The locale to force for [preference], or null to follow the device.
Locale? localeFromPreference(String preference) {
  if (preference == localeSystem) return null;
  final parts = preference.split('_');
  return Locale.fromSubtags(
    languageCode: parts.first,
    scriptCode: parts.length > 1 ? parts[1] : null,
  );
}

/// Persists the language choice in the existing settings table.
class LocaleStore {
  LocaleStore(this._db);

  final OrbitDatabase _db;

  Future<String> load() async {
    final row = await (_db.select(_db.settings)
          ..where((table) => table.key.equals(localeSettingsKey)))
        .getSingleOrNull();
    return decodeLocalePreference(row?.value);
  }

  Stream<String> watch() {
    final query = _db.select(_db.settings)
      ..where((table) => table.key.equals(localeSettingsKey));
    return query.watch().map(
          (rows) => rows.isEmpty
              ? localeSystem
              : decodeLocalePreference(rows.first.value),
        );
  }

  Future<void> save(String preference) {
    return _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: localeSettingsKey,
            value: encodeLocalePreference(preference),
          ),
        );
  }
}
