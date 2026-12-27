import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';
export 'messages.dart';

/// Picks the word for this device in strings with a `device` placeholder.
String get deviceKind => switch (defaultTargetPlatform) {
      TargetPlatform.macOS => 'mac',
      TargetPlatform.windows || TargetPlatform.linux => 'pc',
      _ => 'phone',
    };

/// English strings for code paths without a [BuildContext].
AppLocalizations fallbackLocalizations() =>
    lookupAppLocalizations(const Locale('en'));

extension L10nContext on BuildContext {
  /// Localizations for this context, falling back to English when a test or
  /// isolated widget tree has no localization delegates installed.
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? fallbackLocalizations();
}

/// Devices may report Traditional Chinese by region alone, without a script.
bool _usesTraditionalChinese(Locale locale) =>
    locale.languageCode == 'zh' &&
    (locale.scriptCode == 'Hant' ||
        (locale.scriptCode == null &&
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode)));

/// Resolves the device locale against the app locales, falling back to English.
Locale resolveAppLocale(Locale? locale, Iterable<Locale> supported) {
  if (locale == null) return const Locale('en');
  final traditional = _usesTraditionalChinese(locale);
  for (final candidate in supported) {
    if (candidate.languageCode == locale.languageCode &&
        _usesTraditionalChinese(candidate) == traditional) {
      return candidate;
    }
  }
  return const Locale('en');
}
