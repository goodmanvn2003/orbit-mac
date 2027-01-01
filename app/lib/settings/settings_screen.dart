import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../db/database.dart';
import '../health/health_screen.dart';
import '../l10n/l10n.dart';
import '../library/storage_screen.dart';
import '../library/trash_screen.dart';
import '../mac/mac_export.dart';
import '../main.dart';
import '../onboarding/telegram_signin_screen.dart';
import '../security/app_lock_store.dart';
import '../ui/clean_surfaces.dart';
import '../ui/components.dart';
import '../ui/format.dart';
import '../ui/gallery.dart';
import '../ui/locale_store.dart';
import '../ui/motion.dart';
import '../ui/orbit_feedback.dart';
import '../ui/orbit_icons.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../updates/update_controller.dart';
import '../updates/update_sheet.dart';
import '../vault/local_conversion.dart';
import '../vault/secret_store.dart';
import '../vault/telegram_migration.dart';
import '../vault/telegram_sync.dart';
import '../vault/vault_service.dart';
import 'backup_rules.dart';
import 'recovery_phrase_screen.dart';

const String orbitSourceUrl = 'https://github.com/SachinD6/orbit';

const double _settingsCardGap = 14.0;

final telegramBackendProvider = FutureProvider<String>((ref) async {
  final store = ref.watch(telegramCredentialStoreProvider);
  return await store.readBackend() ?? vaultBackendLocal;
});

final telegramCredentialsProvider =
    FutureProvider<TelegramAppCredentials?>((ref) async {
  final store = ref.watch(telegramCredentialStoreProvider);
  return store.readCredentials();
});

final _settingsStorageSummaryProvider =
    StreamProvider.autoDispose<StorageSummary>((ref) async* {
  final db = ref.watch(databaseProvider);
  final vault = ref.watch(vaultServiceProvider);
  yield await vault.storageSummary();
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onAllTables([db.nodes, db.fileVersions]),
  )) {
    yield await vault.storageSummary();
  }
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  var _savingOcr = false;

  Future<void> _setOcrEnabled(bool enabled) async {
    if (_savingOcr) return;
    final l10n = context.l10n;
    setState(() => _savingOcr = true);
    try {
      await ref.read(ocrSettingsStoreProvider).save(enabled);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.settingsOcrSaveFailed);
    } finally {
      if (mounted) setState(() => _savingOcr = false);
    }
  }

  String _themeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
        ThemeMode.system => l10n.themeSystem,
        ThemeMode.light => l10n.themeLight,
        ThemeMode.dark => l10n.themeDark,
      };

  String _localeLabel(AppLocalizations l10n, String pref) => switch (pref) {
        'en' => l10n.languageEnglish,
        'es' => l10n.languageSpanish,
        'vi' => l10n.languageVietnamese,
        'zh' => l10n.languageChineseSimplified,
        'zh_Hant' => l10n.languageChineseTraditional,
        'ja' => l10n.languageJapanese,
        _ => l10n.languageSystem,
      };

  void _open(Widget page) {
    Navigator.of(context).push(OrbitPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider).valueOrNull ?? ThemeMode.system;
    final localePreference =
        ref.watch(localeProvider).valueOrNull ?? localeSystem;
    final ocrEnabled = ref.watch(ocrEnabledProvider).valueOrNull ?? false;
    final appLockSettings = ref.watch(appLockSettingsProvider).valueOrNull ??
        const AppLockSettings();
    final backupRules =
        ref.watch(backupRulesProvider).valueOrNull ?? const BackupRules();
    final telegramConnected =
        ref.watch(telegramBackendProvider).valueOrNull == vaultBackendTelegram;
    final storage = ref.watch(_settingsStorageSummaryProvider).valueOrNull;
    final update = ref.watch(updateControllerProvider);
    final syncing = ref.watch(telegramSyncProvider) != null;
    final syncStatus = ref.watch(syncStatusProvider).valueOrNull;
    final backupValue = telegramConnected
        ? l10n.settingsBackupStatusConnected
        : syncing && syncStatus != null && syncStatus.phase != SyncPhase.off
            ? syncPhaseLabel(l10n, syncStatus.phase)
            : backupRules.wifiOnly
                ? l10n.settingsBackupStatusWifi
                : l10n.settingsBackupStatusLocal;

    return ColoredBox(
      color: OrbitColors.settingsBackground,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final inset = constraints.maxWidth > 720
                  ? (constraints.maxWidth - 720) / 2
                  : 0.0;
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  OrbitSpacing.page + inset,
                  10,
                  OrbitSpacing.page + inset,
                  40,
                ),
                children: [
                  if (!EmbeddedPage.of(context))
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 20),
                      child: Row(
                        children: [
                          IconButton(
                            key: const ValueKey('settings-back-home'),
                            tooltip: l10n.actionBack,
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              ref.read(selectedTabProvider.notifier).state = 0;
                            },
                            icon: OrbitIcon(
                              OrbitGlyph.chevronLeft,
                              size: 24,
                              color: OrbitColors.textPrimary,
                            ),
                          ),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.tabSettings,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.3,
                                      color: OrbitColors.textPrimary,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                  CleanGroupCard(
                    children: [
                      _SettingsRow(
                        key: const ValueKey('settings-open-storage'),
                        glyph: OrbitGlyph.storage,
                        title: l10n.storageTitle,
                        value: storage == null
                            ? null
                            : formatBytes(storage.liveBytes),
                        onTap: () => _open(const StorageScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings-trash'),
                        glyph: OrbitGlyph.trash,
                        title: l10n.settingsTrashTitle,
                        value: (storage?.trashBytes ?? 0) > 0
                            ? formatBytes(storage!.trashBytes)
                            : null,
                        onTap: () => _open(const TrashScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: _settingsCardGap),
                  CleanGroupCard(
                    children: [
                      _SettingsRow(
                        key: const ValueKey('settings-transfers'),
                        glyph: OrbitGlyph.swapVert,
                        title: l10n.transfersTitle,
                        onTap: () => ref
                            .read(transfersOpenProvider.notifier)
                            .state = true,
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings-backup-nav'),
                        glyph: OrbitGlyph.cloud,
                        title: l10n.settingsBackupSection,
                        value: backupValue,
                        onTap: () => _open(const BackupSettingsScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings-vault-hero'),
                        glyph: telegramConnected
                            ? OrbitGlyph.cloudCheck
                            : OrbitGlyph.lock,
                        title: telegramConnected
                            ? l10n.restoreTelegramConnected
                            : l10n.libraryEncryptedOnPhone(deviceKind),
                        onTap: () => _open(const StorageScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: _settingsCardGap),
                  CleanGroupCard(
                    children: [
                      _SettingsRow(
                        key: const ValueKey('settings-appearance-nav'),
                        glyph: OrbitGlyph.contrast,
                        title: l10n.settingsAppearanceSection,
                        value: _themeLabel(l10n, mode),
                        onTap: () => _open(const AppearanceSettingsScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: _settingsCardGap),
                  CleanGroupCard(
                    children: [
                      _SettingsRow(
                        key: const ValueKey('settings-security-nav'),
                        glyph: OrbitGlyph.shield,
                        title: l10n.settingsSecuritySection,
                        value: appLockSettings.enabled
                            ? l10n.settingsSecurityLockOn
                            : l10n.settingsSecurityLockOff,
                        onTap: () => _open(const SecuritySettingsScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: _settingsCardGap),
                  CleanGroupCard(
                    children: [
                      _SettingsRow(
                        key: const ValueKey('settings-language-nav'),
                        glyph: OrbitGlyph.globe,
                        title: l10n.settingsLanguageSection,
                        value: _localeLabel(l10n, localePreference),
                        onTap: () => _open(const LanguageSettingsScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings-health'),
                        glyph: OrbitGlyph.shieldCheck,
                        title: l10n.settingsHealthTitle,
                        onTap: () => _open(const HealthScreen()),
                      ),
                      _SettingsRow(
                        key: const ValueKey('settings-about-nav'),
                        glyph: OrbitGlyph.info,
                        title: l10n.settingsAboutSection,
                        value: update.currentVersion == null
                            ? null
                            : 'v${displayOrbitVersion(update.currentVersion!)}',
                        onTap: () => _open(const AboutSettingsScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  CleanSectionLabel(l10n.settingsDataPrivacySection),
                  CleanGroupCard(
                    children: [
                      _SettingsPrivacyToggleCard(
                        switchKey: const ValueKey('settings-ocr-toggle'),
                        title: l10n.settingsOcrTitle,
                        description: l10n.settingsOcrShortSubtitle(deviceKind),
                        semanticsLabel: l10n.settingsOcrSemantics,
                        value: ocrEnabled,
                        busy: _savingOcr,
                        onChanged: _setOcrEnabled,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Appearance sub-page matching the reference layout: circular back button,
/// centered title, bordered segmented color scheme well, and two light/dark
/// accent preview cards.
class AppearanceSettingsScreen extends ConsumerStatefulWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  ConsumerState<AppearanceSettingsScreen> createState() =>
      _AppearanceSettingsScreenState();
}

class _AppearanceSettingsScreenState
    extends ConsumerState<AppearanceSettingsScreen> {
  var _savingTheme = false;
  var _savingDynamicColor = false;

  Future<void> _setThemeMode(ThemeMode mode) async {
    if (_savingTheme) return;
    if ((ref.read(themeModeProvider).valueOrNull ?? ThemeMode.system) == mode) {
      return;
    }
    final l10n = context.l10n;
    setState(() => _savingTheme = true);
    try {
      await ref.read(themeModeStoreProvider).save(mode);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.themeSaveFailed);
    } finally {
      if (mounted) setState(() => _savingTheme = false);
    }
  }

  Future<void> _setDynamicColorEnabled(bool enabled) async {
    if (_savingDynamicColor) return;
    final current = ref.read(dynamicColorEnabledProvider).valueOrNull ?? true;
    if (current == enabled) return;
    final l10n = context.l10n;
    setState(() => _savingDynamicColor = true);
    try {
      await ref.read(dynamicColorStoreProvider).save(enabled);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.themeSaveFailed);
    } finally {
      if (mounted) setState(() => _savingDynamicColor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider).valueOrNull ?? ThemeMode.system;
    final dynamicColorEnabled =
        ref.watch(dynamicColorEnabledProvider).valueOrNull ?? true;
    return CleanPageScaffold(
      title: l10n.settingsAppearanceSection,
      children: [
        CleanSectionLabel(l10n.settingsColorSchemeLabel),
        _ReferenceSegmentedControl<ThemeMode>(
          value: mode,
          busy: _savingTheme,
          onSelected: _setThemeMode,
          options: [
            _PillOption(
              value: ThemeMode.system,
              label: l10n.themeSystem,
              key: const ValueKey('theme-system'),
            ),
            _PillOption(
              value: ThemeMode.light,
              label: l10n.themeLight,
              key: const ValueKey('theme-light'),
            ),
            _PillOption(
              value: ThemeMode.dark,
              label: l10n.themeDark,
              key: const ValueKey('theme-dark'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        CleanSectionLabel(l10n.settingsAccentLabel),
        Row(
          children: [
            Expanded(
              child: _AccentPreviewCard(
                key: const ValueKey('accent-orbit-blue'),
                label: l10n.settingsAccentOrbitBlue,
                selected: !dynamicColorEnabled,
                lightDot: OrbitColors.accentSwatchOrbitLight,
                darkDot: OrbitColors.accentSwatchOrbitDark,
                onTap: _savingDynamicColor
                    ? null
                    : () => _setDynamicColorEnabled(false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AccentPreviewCard(
                key: const ValueKey('accent-dynamic'),
                label: l10n.settingsAccentDynamic,
                selected: dynamicColorEnabled,
                lightDot: OrbitColors.dynamicSeed ??
                    OrbitColors.accentSwatchForestLight,
                darkDot: OrbitColors.dynamicSeed == null
                    ? OrbitColors.accentSwatchForestDark
                    : OrbitColors.accent,
                onTap: _savingDynamicColor
                    ? null
                    : () => _setDynamicColorEnabled(true),
              ),
            ),
          ],
        ),
        const SizedBox(height: _settingsCardGap),
        CleanGroupCard(
          children: [
            _SettingsPrivacyToggleCard(
              switchKey: const ValueKey('settings-dynamic-color-toggle'),
              title: l10n.settingsDynamicColorTitle,
              description: l10n.settingsDynamicColorSubtitle,
              semanticsLabel: l10n.settingsDynamicColorSemantics,
              value: dynamicColorEnabled,
              busy: _savingDynamicColor,
              onChanged: _setDynamicColorEnabled,
            ),
          ],
        ),
      ],
    );
  }
}

class _AccentPreviewCard extends StatelessWidget {
  const _AccentPreviewCard({
    super.key,
    required this.label,
    required this.selected,
    required this.lightDot,
    required this.darkDot,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color lightDot;
  final Color darkDot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor =
        selected ? OrbitColors.settingsCta : OrbitColors.settingsSegmentBorder;
    return Material(
      color: OrbitColors.settingsCard,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: AnimatedContainer(
          duration: OrbitMotion.duration(context, OrbitMotion.fast),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MiniLogoTile(
                      background: Colors.white,
                      ringColor: lightDot,
                      dotColor: OrbitColors.surfacePreviewLightInk,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniLogoTile(
                      background: OrbitColors.surfacePreviewDarkCanvas,
                      borderColor: Colors.white.withOpacity(0.10),
                      ringColor: darkDot,
                      dotColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: OrbitColors.textPrimary,
                      ),
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: OrbitColors.settingsCta,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: OrbitIcon(
                          OrbitGlyph.check,
                          size: 14,
                          color: OrbitColors.settingsCtaForeground,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniLogoTile extends StatelessWidget {
  const _MiniLogoTile({
    required this.background,
    required this.ringColor,
    required this.dotColor,
    this.borderColor,
  });

  final Color background;
  final Color ringColor;
  final Color dotColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: borderColor == null ? null : Border.all(color: borderColor!),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ringColor, width: 3.5),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// Language picker sub-page.
class LanguageSettingsScreen extends ConsumerStatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  ConsumerState<LanguageSettingsScreen> createState() =>
      _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState
    extends ConsumerState<LanguageSettingsScreen> {
  var _saving = false;

  Future<void> _setLocale(String preference) async {
    if (_saving) return;
    if ((ref.read(localeProvider).valueOrNull ?? localeSystem) == preference) {
      return;
    }
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(localeStoreProvider).save(preference);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.languageSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final current = ref.watch(localeProvider).valueOrNull ?? localeSystem;
    final options = <(String value, String label, Key key)>[
      (localeSystem, l10n.languageSystem, const ValueKey('language-system')),
      ('en', l10n.languageEnglish, const ValueKey('language-en')),
      ('es', l10n.languageSpanish, const ValueKey('language-es')),
      ('vi', l10n.languageVietnamese, const ValueKey('language-vi')),
      ('zh', l10n.languageChineseSimplified, const ValueKey('language-zh')),
      (
        'zh_Hant',
        l10n.languageChineseTraditional,
        const ValueKey('language-zh_Hant'),
      ),
      ('ja', l10n.languageJapanese, const ValueKey('language-ja')),
    ];
    return CleanPageScaffold(
      title: l10n.settingsLanguageSection,
      children: [
        CleanGroupCard(
          children: [
            for (final option in options)
              _SettingsRow(
                key: option.$3,
                glyph: null,
                title: option.$2,
                trailing: current == option.$1
                    ? OrbitIcon(
                        OrbitGlyph.checkCircle,
                        size: 20,
                        filled: true,
                        color: OrbitColors.accent,
                      )
                    : null,
                showChevron: false,
                busy: _saving && current == option.$1,
                onTap: _saving ? null : () => _setLocale(option.$1),
              ),
          ],
        ),
      ],
    );
  }
}

/// Security sub-page containing recovery phrase, local index note, app lock,
/// screenshot protection, and lock timeout.
class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState
    extends ConsumerState<SecuritySettingsScreen> {
  var _appLockBusy = false;
  var _screenshotBusy = false;
  var _timeoutBusy = false;

  bool get _busy => _appLockBusy || _screenshotBusy || _timeoutBusy;

  Future<void> _setAppLock(bool enabled) async {
    if (_busy) return;
    final l10n = context.l10n;
    final store = ref.read(appLockStoreProvider);
    final service = ref.read(appLockServiceProvider);
    setState(() => _appLockBusy = true);
    try {
      if (!enabled) {
        final current = await store.load();
        await store.save(current.copyWith(enabled: false));
        await service.setSecureFlag(false);
        return;
      }
      final secure = await service.isDeviceSecure();
      if (!mounted) return;
      if (!secure) {
        OrbitToast.show(context, l10n.settingsAppLockNoScreenLock(deviceKind));
        return;
      }
      final ok = await service.authenticate(
        title: l10n.settingsAppLockEnableTitle,
        subtitle: l10n.settingsAppLockConfirmSubtitle,
        description: l10n.settingsAppLockConfirmDescription,
      );
      if (!mounted) return;
      if (!ok) {
        OrbitToast.show(context, l10n.settingsAppLockVerifyFailed);
        return;
      }
      final current = await store.load();
      await store.save(current.copyWith(enabled: true));
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.settingsAppLockSaveFailed);
    } finally {
      if (mounted) setState(() => _appLockBusy = false);
    }
  }

  Future<void> _setScreenshot(bool enabled) async {
    if (_busy) return;
    final l10n = context.l10n;
    final store = ref.read(appLockStoreProvider);
    final service = ref.read(appLockServiceProvider);
    setState(() => _screenshotBusy = true);
    try {
      final current = await store.load();
      if (!current.enabled) return;
      await store.save(current.copyWith(screenshotProtection: enabled));
      await service.setSecureFlag(enabled);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.settingsAppLockSaveFailed);
    } finally {
      if (mounted) setState(() => _screenshotBusy = false);
    }
  }

  Future<void> _setTimeout(int seconds) async {
    if (_busy) return;
    final l10n = context.l10n;
    final store = ref.read(appLockStoreProvider);
    setState(() => _timeoutBusy = true);
    try {
      final current = await store.load();
      await store.save(current.copyWith(timeoutSeconds: seconds));
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.settingsAppLockSaveFailed);
    } finally {
      if (mounted) setState(() => _timeoutBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final settings = ref.watch(appLockSettingsProvider).valueOrNull ??
        const AppLockSettings();
    final appLockEnabled = settings.enabled;
    final screenshotEnabled = appLockEnabled && settings.screenshotProtection;

    return CleanPageScaffold(
      title: l10n.settingsSecuritySection,
      children: [
        CleanGroupCard(
          children: [
            _SettingsRow(
              key: const ValueKey('settings-recovery-phrase'),
              glyph: OrbitGlyph.key,
              title: l10n.recoveryPhraseTitle,
              onTap: () => Navigator.of(context).push(
                OrbitPageRoute<void>(
                  builder: (_) => const RecoveryPhraseScreen(),
                ),
              ),
            ),
            _SettingsRow(
              glyph: OrbitGlyph.lock,
              title: l10n.settingsLocalIndexTitle,
              subtitle: l10n.settingsLocalIndexSubtitle(deviceKind),
              showChevron: false,
            ),
          ],
        ),
        const SizedBox(height: _settingsCardGap),
        CleanGroupCard(
          children: [
            _SettingsSwitchRow(
              switchKey: const ValueKey('settings-app-lock-toggle'),
              glyph: OrbitGlyph.fingerprint,
              title: l10n.settingsAppLockTitle,
              semanticsLabel: l10n.settingsAppLockTitle,
              value: appLockEnabled,
              enabled: !_busy,
              busy: _appLockBusy,
              onChanged: _setAppLock,
            ),
            _SettingsSwitchRow(
              switchKey: const ValueKey('settings-screenshot-toggle'),
              glyph: OrbitGlyph.scan,
              title: l10n.settingsBlockScreenshotsTitle,
              semanticsLabel: l10n.settingsBlockScreenshotsTitle,
              value: screenshotEnabled,
              enabled: appLockEnabled && !_busy,
              busy: _screenshotBusy,
              onChanged: _setScreenshot,
            ),
          ],
        ),
        if (appLockEnabled) ...[
          const SizedBox(height: 20),
          CleanSectionLabel(l10n.settingsLockAfter),
          _ReferenceSegmentedControl<int>(
            value: settings.timeoutSeconds,
            busy: _busy,
            onSelected: _setTimeout,
            options: [
              _PillOption(
                value: 0,
                label: l10n.settingsLockImmediately,
                key: const ValueKey('app-lock-timeout-0'),
              ),
              _PillOption(
                value: 60,
                label: l10n.settingsLockOneMinute,
                key: const ValueKey('app-lock-timeout-60'),
              ),
              _PillOption(
                value: 300,
                label: l10n.settingsLockFiveMinutes,
                key: const ValueKey('app-lock-timeout-300'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Backup & export sub-page containing Telegram backup migration, upload
/// rules, camera folder auto-import, resilient mode, and plaintext export.
class BackupSettingsScreen extends ConsumerStatefulWidget {
  const BackupSettingsScreen({super.key});

  @override
  ConsumerState<BackupSettingsScreen> createState() =>
      _BackupSettingsScreenState();
}

class _BackupSettingsScreenState extends ConsumerState<BackupSettingsScreen> {
  var _wifiBusy = false;
  var _chargingBusy = false;
  var _cameraBusy = false;
  var _migrating = false;
  var _switchingKey = false;
  var _savingResilient = false;
  var _exporting = false;

  bool get _busy =>
      _wifiBusy ||
      _chargingBusy ||
      _cameraBusy ||
      _migrating ||
      _switchingKey ||
      _savingResilient ||
      _exporting;

  Future<void> _connectTelegramBackup() async {
    if (_busy) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context, rootNavigator: true);
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('settings-telegram-confirm-dialog'),
      confirmKey: const ValueKey('settings-telegram-confirm'),
      title: l10n.settingsTelegramConfirmTitle,
      body: l10n.settingsTelegramConfirmBody,
      confirmLabel: l10n.settingsTelegramConfirmAction,
    );
    if (!confirmed || !mounted) return;
    final store = ref.read(telegramCredentialStoreProvider);
    final support = ref.read(appDirectoryProvider);
    final authFactory = ref.read(telegramAuthFactoryProvider);
    final transportFactory = ref.read(telegramTransportFactoryProvider);
    final result = await navigator.push<TelegramSignInResult>(
      OrbitPageRoute<TelegramSignInResult>(
        builder: (_) => TelegramSignInScreen(
          credentialStore: store,
          authFactory: authFactory,
          transportFactory: transportFactory,
          supportDirectory: support,
          persistOnReady: false,
        ),
      ),
    );
    if (!mounted || result == null) return;
    final session = ref.read(vaultSessionProvider);
    final db = ref.read(databaseProvider);
    final vaultRoot = ref.read(vaultServiceProvider).vaultRoot ?? support;
    final localGateway = ref.read(telegramGatewayProvider);
    final environmentOpener = ref.read(telegramEnvironmentOpenerProvider);
    final reopen = ref.read(vaultReopenProvider);
    final queue = ref.read(transferQueueProvider);
    setState(() => _migrating = true);
    final progress =
        ValueNotifier<({int done, int total})>((done: 0, total: 0));
    var dialogOpen = true;
    final dialogClosed = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          key: const ValueKey('settings-telegram-progress-dialog'),
          title: Text(dialogContext.l10n.settingsTelegramProgressTitle),
          content: ValueListenableBuilder<({int done, int total})>(
            valueListenable: progress,
            builder: (context, value, _) {
              final l10n = context.l10n;
              final total = value.total;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.settingsTelegramProgressBody),
                  const SizedBox(height: OrbitSpacing.three),
                  LinearProgressIndicator(
                    value: total > 0 ? value.done / total : 0,
                  ),
                  const SizedBox(height: OrbitSpacing.two),
                  Text(
                    total > 0
                        ? l10n.settingsTelegramProgressCount(
                            value.done,
                            value.total,
                          )
                        : l10n.settingsTelegramProgressPreparing,
                    key: const ValueKey('settings-telegram-progress-text'),
                    style: orbitTabularStyle(
                      Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ).whenComplete(() => dialogOpen = false);
    var migrated = false;
    try {
      if (session == null) throw StateError('no vault session');
      await queue.freezeForMigration();
      await migrateLocalVaultToTelegram(
        session: session,
        db: db,
        vaultRoot: vaultRoot,
        localGateway: localGateway,
        credentialStore: store,
        credentials: TelegramAppCredentials(
          apiId: result.apiId,
          apiHash: result.apiHash,
        ),
        environmentOpener: environmentOpener,
        support: support,
        onProgress: (done, total) {
          progress.value = (done: done, total: total);
        },
      );
      migrated = true;
    } on Object {
      if (mounted) {
        OrbitToast.show(
          context,
          l10n.settingsTelegramMigrateFailed(deviceKind),
        );
      }
    } finally {
      if (!migrated) queue.thaw();
      if (dialogOpen && navigator.mounted) navigator.pop();
      unawaited(dialogClosed.whenComplete(progress.dispose));
      if (mounted) setState(() => _migrating = false);
    }
    if (!migrated) return;
    try {
      await reopen();
    } finally {
      queue.thaw();
    }
  }

  /// Moves a Telegram-backed vault to this computer, with sync turned on.
  Future<void> _keepLocal() async {
    if (_busy) return;
    final l10n = context.l10n;
    final db = ref.read(databaseProvider);
    final sizes = {
      for (final entry in await db.allVersionsWithParts())
        for (final part in entry.parts) part.remoteFileId: part.size,
    };
    if (!mounted) return;
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('settings-keep-local-dialog'),
      confirmKey: const ValueKey('settings-keep-local-confirm'),
      title: l10n.keepLocalConfirmTitle(deviceKind),
      body: l10n.keepLocalConfirmBody(
        deviceKind,
        formatBytes(sizes.values.fold(0, (sum, size) => sum + size)),
      ),
      confirmLabel: l10n.keepLocalAction,
    );
    if (!confirmed || !mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final session = ref.read(vaultSessionProvider);
    final vaultRoot = ref.read(vaultServiceProvider).vaultRoot;
    final gateway = ref.read(telegramGatewayProvider);
    final metadata = ref.read(metadataGatewayProvider);
    final store = ref.read(telegramCredentialStoreProvider);
    final reopen = ref.read(vaultReopenProvider);
    final queue = ref.read(transferQueueProvider);
    setState(() => _migrating = true);
    final progress = ValueNotifier<({int done, int total})?>(null);
    var stopped = false;
    var dialogOpen = true;
    final dialogClosed = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: _KeepLocalDialog(
          progress: progress,
          onStop: () => stopped = true,
        ),
      ),
    ).whenComplete(() => dialogOpen = false);
    var converted = false;
    String? message;
    try {
      final chatId = await store.readChatId();
      if (session == null || vaultRoot == null || chatId == null) {
        throw StateError('no Telegram vault is open');
      }
      await queue.freezeForMigration();
      await convertToLocalVault(
        session: session,
        db: db,
        vaultRoot: vaultRoot,
        telegram: gateway,
        telegramMetadata: metadata,
        chatId: chatId,
        isCancelled: () => stopped,
        onProgress: (done, total) =>
            progress.value = (done: done, total: total),
      );
      converted = true;
    } on LocalConversionCancelled {
      message = l10n.keepLocalStopped;
    } on LocalConversionException catch (error) {
      message = switch (error.problem) {
        LocalConversionProblem.unfinishedTransfers => l10n.keepLocalUnfinished,
        LocalConversionProblem.changedElsewhere =>
          l10n.keepLocalElsewhere(deviceKind),
      };
    } on Object {
      message = l10n.keepLocalFailed;
    } finally {
      if (!converted) queue.thaw();
      if (dialogOpen && navigator.mounted) navigator.pop();
      unawaited(dialogClosed.whenComplete(progress.dispose));
      if (mounted) setState(() => _migrating = false);
    }
    if (message != null && mounted) OrbitToast.show(context, message);
    // The old transfer queue stays frozen: it still points at Telegram.
    if (converted) await reopen();
  }

  Future<void> _switchTelegramKey() async {
    if (_busy) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context, rootNavigator: true);
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('settings-telegram-byo-dialog'),
      confirmKey: const ValueKey('settings-telegram-byo-confirm'),
      title: l10n.settingsTelegramByoConfirmTitle,
      body: l10n.settingsTelegramByoConfirmBody,
      confirmLabel: l10n.settingsTelegramByoConfirmAction,
    );
    if (!confirmed || !mounted) return;
    final store = ref.read(telegramCredentialStoreProvider);
    final support = ref.read(appDirectoryProvider);
    final authFactory = ref.read(telegramAuthFactoryProvider);
    final transportFactory = ref.read(telegramTransportFactoryProvider);
    final queue = ref.read(transferQueueProvider);
    final switchKey = ref.read(vaultSwitchTelegramKeyProvider);
    const stagingSubdir = 'telegram-tdlib-switch';
    final stagedDir = Directory(p.join(support.path, 'orbit', stagingSubdir));
    setState(() => _switchingKey = true);
    var switched = false;
    try {
      await queue.freezeForMigration();
      if (stagedDir.existsSync()) stagedDir.deleteSync(recursive: true);
      final result = await navigator.push<TelegramSignInResult>(
        OrbitPageRoute<TelegramSignInResult>(
          builder: (_) => TelegramSignInScreen(
            credentialStore: store,
            authFactory: authFactory,
            transportFactory: transportFactory,
            supportDirectory: support,
            persistOnReady: false,
            tdlibSubdirectory: stagingSubdir,
          ),
        ),
      );
      if (result == null) {
        if (stagedDir.existsSync()) stagedDir.deleteSync(recursive: true);
        return;
      }
      await switchKey(result, stagedTdlibDir: stagedDir);
      switched = true;
      ref.invalidate(telegramCredentialsProvider);
    } on Object {
      if (stagedDir.existsSync()) {
        try {
          stagedDir.deleteSync(recursive: true);
        } on Object {
          // Best-effort cleanup of failed staging directory.
        }
      }
      if (mounted) OrbitToast.show(context, l10n.settingsTelegramSwitchFailed);
    } finally {
      if (!switched) queue.thaw();
      if (mounted) setState(() => _switchingKey = false);
    }
  }

  Future<void> _saveWifi(bool value) async {
    if (_busy) return;
    final l10n = context.l10n;
    final store = ref.read(backupRulesStoreProvider);
    setState(() => _wifiBusy = true);
    try {
      final current = await store.load();
      await store.save(current.copyWith(wifiOnly: value));
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.cameraFolderSaveFailed);
    } finally {
      if (mounted) setState(() => _wifiBusy = false);
    }
  }

  Future<void> _saveCharging(bool value) async {
    if (_busy) return;
    final l10n = context.l10n;
    final store = ref.read(backupRulesStoreProvider);
    setState(() => _chargingBusy = true);
    try {
      final current = await store.load();
      await store.save(current.copyWith(chargingOnly: value));
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.cameraFolderSaveFailed);
    } finally {
      if (mounted) setState(() => _chargingBusy = false);
    }
  }

  Future<void> _removeCameraFolder(String path) async {
    if (_busy) return;
    final l10n = context.l10n;
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('backup-camera-remove-dialog'),
      confirmKey: const ValueKey('backup-camera-remove-confirm'),
      title: l10n.cameraFolderRemoveConfirmTitle,
      body: l10n.cameraFolderRemoveConfirmBody(path),
      confirmLabel: l10n.settingsBackupCameraRemove,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _cameraBusy = true);
    final store = ref.read(backupRulesStoreProvider);
    try {
      final current = await store.load();
      await store.save(current.copyWith(cameraFolderPath: null));
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.cameraFolderSaveFailed);
    } finally {
      if (mounted) setState(() => _cameraBusy = false);
    }
  }

  Future<void> _pickCameraFolder() async {
    if (_busy) return;
    final l10n = context.l10n;
    final store = ref.read(backupRulesStoreProvider);
    setState(() => _cameraBusy = true);
    try {
      String? target;
      try {
        target = await FilePicker.platform.getDirectoryPath();
      } on Object {
        if (!mounted) return;
        OrbitToast.show(context, l10n.folderPickerFailed);
        return;
      }
      if (target == null || !mounted) return;
      final current = await store.load();
      await store.save(current.copyWith(cameraFolderPath: target));
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.cameraFolderSaveFailed);
    } finally {
      if (mounted) setState(() => _cameraBusy = false);
    }
  }

  Future<void> _setResilientEnabled(bool enabled) async {
    if (_savingResilient) return;
    final l10n = context.l10n;
    setState(() => _savingResilient = true);
    try {
      await ref.read(resilientModeStoreProvider).save(enabled);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.settingsResilientSaveFailed);
    } finally {
      if (mounted) setState(() => _savingResilient = false);
    }
  }

  Future<void> _exportAll() async {
    if (_exporting) return;
    if (orbitIsDesktop) {
      setState(() => _exporting = true);
      try {
        final top = await ref.read(databaseProvider).childrenOf(null);
        if (mounted) {
          await macExport(context, ref, [for (final row in top) row.id]);
        }
      } finally {
        if (mounted) setState(() => _exporting = false);
      }
      return;
    }
    final l10n = context.l10n;
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('export-confirm-dialog'),
      confirmKey: const ValueKey('export-confirm'),
      title: l10n.exportConfirmTitle,
      body: l10n.exportConfirmBody,
      confirmLabel: l10n.exportConfirmAction,
    );
    if (!confirmed || !mounted) return;
    setState(() => _exporting = true);
    try {
      String? target;
      try {
        target = await FilePicker.platform.getDirectoryPath();
      } on Object {
        if (!mounted) return;
        OrbitToast.show(context, l10n.folderPickerFailed);
        return;
      }
      if (target == null || !mounted) return;
      final manifest =
          await ref.read(vaultServiceProvider).exportAll(Directory(target));
      if (!mounted) return;
      final failed = manifest.failed.length;
      OrbitToast.show(
        context,
        failed == 0
            ? l10n.exportFailedCount(manifest.exported.length, target)
            : l10n.exportFailedPartial(manifest.exported.length, failed),
      );
    } on VaultServiceException catch (error) {
      if (!mounted) return;
      OrbitToast.show(context, error.message);
    } on Object {
      if (!mounted) return;
      OrbitToast.show(context, l10n.exportVaultFailed);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final rules =
        ref.watch(backupRulesProvider).valueOrNull ?? const BackupRules();
    final cameraPath = rules.cameraFolderPath;
    final telegramBackend = ref.watch(telegramBackendProvider);
    final telegramConnected =
        telegramBackend.valueOrNull == vaultBackendTelegram;
    final telegramAvailable = !telegramBackend.isLoading &&
        !telegramBackend.hasError &&
        !telegramConnected;
    final telegramCreds = ref.watch(telegramCredentialsProvider).valueOrNull;
    final bundledCreds = ref.watch(bundledTelegramCredentialsProvider);
    final usingSharedKey = telegramCreds != null &&
        bundledCreds != null &&
        telegramCreds.apiId == bundledCreds.apiId;
    final apiIdText = telegramCreds?.apiId.toString() ?? '';
    final lastFour = apiIdText.length <= 4
        ? apiIdText
        : apiIdText.substring(apiIdText.length - 4);
    final resilientEnabled =
        ref.watch(resilientModeEnabledProvider).valueOrNull ?? false;

    return CleanPageScaffold(
      title: l10n.settingsBackupSection,
      children: [
        if (ref.watch(telegramSyncProvider) case final engine?)
          _SyncCard(engine: engine)
        else
          CleanGroupCard(
            children: [
              _SettingsRow(
                key: const ValueKey('settings-telegram-backup'),
                glyph: telegramConnected
                    ? OrbitGlyph.cloudCheck
                    : OrbitGlyph.cloud,
                title: telegramConnected
                    ? l10n.settingsTelegramConnectedTitle
                    : l10n.settingsTelegramBackupTitle,
                subtitle: telegramConnected
                    ? l10n.settingsTelegramConnectedSubtitle
                    : l10n.settingsTelegramBackupSubtitle,
                trailing: telegramConnected
                    ? OrbitIcon(
                        OrbitGlyph.checkCircle,
                        size: 20,
                        filled: true,
                        color: OrbitColors.success,
                      )
                    : null,
                showChevron: !telegramConnected,
                busy: _migrating,
                onTap: !telegramAvailable || _migrating
                    ? null
                    : _connectTelegramBackup,
              ),
              if (telegramConnected && orbitIsDesktop)
                _SettingsRow(
                  key: const ValueKey('settings-keep-local'),
                  glyph: OrbitGlyph.download,
                  title: l10n.keepLocalTitle(deviceKind),
                  subtitle: l10n.keepLocalSubtitle(deviceKind),
                  busy: _migrating,
                  onTap: _busy ? null : _keepLocal,
                ),
            ],
          ),
        if (telegramConnected) ...[
          const SizedBox(height: _settingsCardGap),
          CleanGroupCard(
            key: const ValueKey('settings-telegram-byo-card'),
            dividers: false,
            padding: usingSharedKey
                ? const EdgeInsets.all(CleanMetrics.rowHorizontalPadding)
                : EdgeInsets.zero,
            children: usingSharedKey
                ? [
                    Row(
                      children: [
                        OrbitIcon(
                          OrbitGlyph.shieldCheck,
                          size: 20,
                          color: OrbitColors.accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.settingsTelegramByoTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: OrbitColors.textPrimary,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.settingsTelegramByoBody,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            color: OrbitColors.textSecondary,
                            height: 1.44,
                          ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OrbitBusyButton(
                        key: const ValueKey('settings-telegram-switch-key'),
                        busy: _switchingKey,
                        onPressed: _busy ? null : _switchTelegramKey,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          backgroundColor: OrbitColors.settingsCta,
                          foregroundColor: OrbitColors.settingsCtaForeground,
                          disabledBackgroundColor:
                              OrbitColors.settingsSubtleButton,
                          disabledForegroundColor: OrbitColors.textSecondary,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          l10n.settingsTelegramByoAction,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ]
                : [
                    _SettingsRow(
                      glyph: OrbitGlyph.shieldCheck,
                      title: l10n.settingsTelegramPersonalKeyTitle,
                      subtitle:
                          l10n.settingsTelegramPersonalKeySubtitle(lastFour),
                      trailing: TextButton(
                        key: const ValueKey('settings-telegram-switch-key'),
                        onPressed: _busy ? null : _switchTelegramKey,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: OrbitColors.accent,
                        ),
                        child: Text(
                          l10n.settingsTelegramChangeKeyAction,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      showChevron: false,
                      busy: _switchingKey,
                      onTap: _busy ? null : _switchTelegramKey,
                    ),
                  ],
          ),
        ],
        const SizedBox(height: _settingsCardGap),
        CleanGroupCard(
          children: [
            _SettingsSwitchRow(
              switchKey: const ValueKey('backup-wifi-only'),
              glyph: OrbitGlyph.wifi,
              title: l10n.settingsBackupWifiTitle,
              semanticsLabel: l10n.settingsBackupWifiSemantics,
              value: rules.wifiOnly,
              enabled: !_busy,
              busy: _wifiBusy,
              onChanged: _saveWifi,
            ),
            _SettingsSwitchRow(
              switchKey: const ValueKey('backup-charging-only'),
              glyph: OrbitGlyph.battery,
              title: l10n.settingsBackupChargingTitle,
              semanticsLabel: l10n.settingsBackupChargingSemantics,
              value: rules.chargingOnly,
              enabled: !_busy,
              busy: _chargingBusy,
              onChanged: _saveCharging,
            ),
            _SettingsRow(
              key: const ValueKey('backup-camera-folder'),
              glyph: OrbitGlyph.image,
              title: l10n.settingsBackupCameraTitle,
              subtitle: cameraPath ?? l10n.settingsBackupCameraNotSet,
              trailing: cameraPath == null
                  ? null
                  : TextButton(
                      key: const ValueKey('backup-camera-remove'),
                      onPressed:
                          _busy ? null : () => _removeCameraFolder(cameraPath),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      child: Text(l10n.settingsBackupCameraRemove),
                    ),
              showChevron: cameraPath == null,
              busy: _cameraBusy,
              onTap: _busy ? null : _pickCameraFolder,
            ),
          ],
        ),
        const SizedBox(height: 18),
        CleanSectionLabel(l10n.settingsResilienceSection),
        CleanGroupCard(
          children: [
            _SettingsPrivacyToggleCard(
              switchKey: const ValueKey('settings-resilient-toggle'),
              title: l10n.settingsResilientTitle,
              description: l10n.settingsResilientSubtitle,
              semanticsLabel: l10n.settingsResilientSemantics,
              value: resilientEnabled,
              busy: _savingResilient,
              onChanged: _setResilientEnabled,
            ),
          ],
        ),
        const SizedBox(height: _settingsCardGap),
        CleanGroupCard(
          children: [
            _SettingsRow(
              key: const ValueKey('settings-export'),
              glyph: OrbitGlyph.download,
              title: l10n.settingsExportTitle,
              subtitle: _exporting ? l10n.settingsExportSubtitleProgress : null,
              busy: _exporting,
              onTap: _exporting ? null : _exportAll,
            ),
          ],
        ),
      ],
    );
  }
}

/// About sub-page consolidating updates, storage info, design gallery,
/// source code link, MIT license, and Telegram API disclosure.
class AboutSettingsScreen extends ConsumerWidget {
  const AboutSettingsScreen({super.key});

  Future<void> _openUpdates(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(updateControllerProvider.notifier);
    final current = ref.read(updateControllerProvider);
    if (current.release != null && current.phase != UpdatePhase.checking) {
      await showUpdateSheet(context);
      return;
    }
    await controller.checkForUpdate();
    if (!context.mounted) return;
    final next = ref.read(updateControllerProvider);
    if (next.release != null && next.phase == UpdatePhase.available) {
      await showUpdateSheet(context);
    }
  }

  Future<void> _copySource(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: orbitSourceUrl));
    if (!context.mounted) return;
    OrbitToast.show(context, context.l10n.settingsSourceCopied);
  }

  Future<void> _showInfoSheet(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OrbitColors.settingsCard,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: OrbitColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: OrbitColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Theme.of(context);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final update = ref.watch(updateControllerProvider);
    return CleanPageScaffold(
      title: l10n.settingsAboutSection,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 22),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: OrbitColors.settingsCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: OrbitColors.settingsCardBorder),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: OrbitColors.accent, width: 3.5),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: OrbitColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Orbit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: OrbitColors.textPrimary,
                ),
              ),
              if (update.currentVersion != null) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.settingsVersionLabel(
                    displayOrbitVersion(update.currentVersion!),
                  ),
                  style: orbitTabularStyle(
                    theme.textTheme.bodySmall?.copyWith(
                      color: OrbitColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        CleanGroupCard(
          children: [
            _SettingsRow(
              key: const ValueKey('settings-updates'),
              glyph: OrbitGlyph.download,
              title: l10n.settingsUpdatesTitle,
              subtitle: localizedUpdateTileSubtitle(l10n, update),
              value: update.currentVersion == null
                  ? null
                  : 'v${displayOrbitVersion(update.currentVersion!)}',
              showChevron: update.currentVersion == null,
              onTap: () => _openUpdates(context, ref),
            ),
            _SettingsRow(
              key: const ValueKey('settings-where-files'),
              glyph: OrbitGlyph.info,
              title: l10n.settingsWhereFilesTitle,
              onTap: () => _showInfoSheet(
                context,
                title: l10n.settingsWhereFilesTitle,
                body: l10n.settingsWhereFilesSubtitle(deviceKind),
              ),
            ),
            _SettingsRow(
              key: const ValueKey('settings-design-gallery'),
              glyph: OrbitGlyph.palette,
              title: l10n.settingsDesignGalleryTitle,
              onTap: () => Navigator.of(context).push(
                OrbitPageRoute<void>(
                  builder: (_) => const DesignGalleryScreen(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        CleanSectionLabel(l10n.settingsOpenSourceSection),
        CleanGroupCard(
          children: [
            _SettingsRow(
              glyph: OrbitGlyph.code,
              title: l10n.settingsSourceCodeTitle,
              subtitle: orbitSourceUrl,
              trailing: OrbitIcon(
                OrbitGlyph.copy,
                size: 18,
                color: OrbitColors.textSecondary,
              ),
              showChevron: false,
              onTap: () => _copySource(context),
            ),
            _SettingsRow(
              glyph: OrbitGlyph.balance,
              title: l10n.settingsMitTitle,
              onTap: () => _showInfoSheet(
                context,
                title: l10n.settingsMitTitle,
                body: l10n.settingsMitSubtitle,
              ),
            ),
            _SettingsRow(
              glyph: OrbitGlyph.cloud,
              title: l10n.settingsTelegramApiTitle,
              onTap: () => _showInfoSheet(
                context,
                title: l10n.settingsTelegramApiTitle,
                body: l10n.settingsTelegramApiSubtitle,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String syncPhaseLabel(AppLocalizations l10n, SyncPhase phase) =>
    switch (phase) {
      SyncPhase.off => l10n.syncStatusOff,
      SyncPhase.notConnected => l10n.syncStatusNotConnected,
      SyncPhase.paused => l10n.syncStatusPaused,
      SyncPhase.syncing => l10n.syncStatusSyncing,
      SyncPhase.waiting => l10n.syncStatusWaiting,
      SyncPhase.needsAttention => l10n.syncStatusAttention,
      SyncPhase.upToDate => l10n.syncStatusUpToDate,
    };

class _KeepLocalDialog extends StatefulWidget {
  const _KeepLocalDialog({required this.progress, required this.onStop});

  final ValueListenable<({int done, int total})?> progress;
  final VoidCallback onStop;

  @override
  State<_KeepLocalDialog> createState() => _KeepLocalDialogState();
}

class _KeepLocalDialogState extends State<_KeepLocalDialog> {
  var _stopping = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      key: const ValueKey('settings-keep-local-progress'),
      title: Text(l10n.keepLocalProgressTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: ValueListenableBuilder<({int done, int total})?>(
          valueListenable: widget.progress,
          builder: (context, value, _) {
            final counted = value != null && value.total > 0;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.keepLocalProgressBody),
                const SizedBox(height: OrbitSpacing.three),
                LinearProgressIndicator(
                  value: counted ? value.done / value.total : null,
                ),
                const SizedBox(height: OrbitSpacing.two),
                Text(
                  counted
                      ? l10n.settingsTelegramProgressCount(
                          value.done,
                          value.total,
                        )
                      : l10n.keepLocalPreparing,
                  style:
                      orbitTabularStyle(Theme.of(context).textTheme.bodySmall),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('settings-keep-local-stop'),
          onPressed: _stopping
              ? null
              : () {
                  widget.onStop();
                  setState(() => _stopping = true);
                },
          child: Text(l10n.keepLocalStop),
        ),
      ],
    );
  }
}

enum _SyncOffChoice { keep, delete }

/// Sync switch, live status, and the one action that status calls for.
class _SyncCard extends ConsumerStatefulWidget {
  const _SyncCard({required this.engine});

  final TelegramSyncEngine engine;

  @override
  ConsumerState<_SyncCard> createState() => _SyncCardState();
}

class _SyncCardState extends ConsumerState<_SyncCard> {
  var _busy = false;
  var _hasCopy = false;

  TelegramSyncEngine get _engine => widget.engine;

  @override
  void initState() {
    super.initState();
    unawaited(_checkCopy());
  }

  Future<void> _checkCopy() async {
    final hasCopy = await _engine.hasRemoteCopy();
    if (mounted) setState(() => _hasCopy = hasCopy);
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      await _checkCopy();
      if (mounted) setState(() => _busy = false);
    }
  }

  /// False when sign-in was cancelled.
  Future<bool> _signIn() async {
    final store = ref.read(telegramCredentialStoreProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    // TDLib allows one user of its files, and the sign-in screen is next.
    await _engine.release();
    final result = await navigator.push<TelegramSignInResult>(
      OrbitPageRoute<TelegramSignInResult>(
        builder: (_) => TelegramSignInScreen(
          credentialStore: store,
          authFactory: ref.read(telegramAuthFactoryProvider),
          transportFactory: ref.read(telegramTransportFactoryProvider),
          supportDirectory: ref.read(appDirectoryProvider),
          persistOnReady: false,
        ),
      ),
    );
    if (result == null) return false;
    await store.saveCredentials(apiId: result.apiId, apiHash: result.apiHash);
    return true;
  }

  Future<void> _connect() => _guard(() async {
        await _signIn();
        unawaited(_engine.syncNow());
      });

  Future<void> _turnOn() async {
    final l10n = context.l10n;
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('settings-sync-on-dialog'),
      confirmKey: const ValueKey('settings-sync-on-confirm'),
      title: l10n.syncOnConfirmTitle,
      body: l10n.syncSubtitle(deviceKind),
      confirmLabel: l10n.settingsTelegramConfirmAction,
    );
    if (!confirmed || !mounted) return;
    await _guard(() async {
      final store = ref.read(telegramCredentialStoreProvider);
      if (await store.readCredentials() == null) {
        if (!mounted || !await _signIn()) return;
      }
      // The first upload can take hours, so the switch does not wait for it.
      unawaited(_engine.setEnabled(true));
    });
  }

  Future<void> _turnOff() async {
    final l10n = context.l10n;
    // The first upload may have created the copy since this card opened.
    await _checkCopy();
    if (!mounted) return;
    final choice = await showDialog<_SyncOffChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('settings-sync-off-dialog'),
        title: Text(l10n.syncOffTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(l10n.syncOffBody(deviceKind)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionCancel),
          ),
          if (_hasCopy)
            TextButton(
              key: const ValueKey('settings-sync-off-delete'),
              style: TextButton.styleFrom(
                foregroundColor: OrbitColors.danger,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_SyncOffChoice.delete),
              child: Text(l10n.syncOffDelete),
            ),
          FilledButton(
            key: const ValueKey('settings-sync-off-keep'),
            onPressed: () =>
                Navigator.of(dialogContext).pop(_SyncOffChoice.keep),
            child: Text(l10n.syncOffKeep),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == _SyncOffChoice.delete && !await _confirmDelete()) return;
    await _guard(() async {
      await _engine.setEnabled(false);
      if (choice == _SyncOffChoice.delete) await _deleteCopy();
    });
  }

  Future<bool> _confirmDelete() => OrbitConfirmDialog.show(
        context,
        key: const ValueKey('settings-sync-delete-dialog'),
        confirmKey: const ValueKey('settings-sync-delete-confirm'),
        title: context.l10n.syncDeleteTitle,
        body: context.l10n.syncDeleteBody(deviceKind),
        confirmLabel: context.l10n.actionDelete,
        destructive: true,
      );

  Future<void> _deleteCopy() async {
    final l10n = context.l10n;
    String message;
    try {
      await _engine.deleteRemoteCopy();
      message = l10n.syncDeleted;
    } on SyncConflictException {
      message = l10n.syncProblemElsewhere(deviceKind);
    } on Object {
      message = l10n.syncDeleteFailed;
    }
    if (mounted) OrbitToast.show(context, message);
  }

  Future<void> _deleteLeftCopy() async {
    if (await _confirmDelete()) await _guard(_deleteCopy);
  }

  String? _detail(AppLocalizations l10n, SyncStatus status) =>
      switch (status.phase) {
        SyncPhase.off => null,
        SyncPhase.notConnected => l10n.syncNotConnectedBody,
        SyncPhase.syncing when status.total > 0 =>
          l10n.settingsTelegramProgressCount(status.done, status.total),
        SyncPhase.waiting => l10n.syncWaitingBody,
        SyncPhase.needsAttention => switch (status.problem) {
            SyncProblem.changedElsewhere =>
              l10n.syncProblemElsewhere(deviceKind),
            SyncProblem.upload => l10n.syncProblemUpload(deviceKind),
            _ => l10n.syncProblemConnection,
          },
        _ => null,
      };

  Widget _action(String key, String label, VoidCallback onPressed) =>
      TextButton(
        key: ValueKey(key),
        onPressed: _busy ? null : onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: OrbitColors.accent,
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(syncStatusProvider).valueOrNull ?? _engine.status;
    final on = status.phase != SyncPhase.off;
    final last = status.lastSuccess;
    final detail = _detail(l10n, status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CleanGroupCard(
          children: [
            _SettingsSwitchRow(
              switchKey: const ValueKey('settings-sync-toggle'),
              glyph: OrbitGlyph.cloud,
              title: l10n.syncTitle,
              semanticsLabel: l10n.syncTitle,
              value: on,
              busy: _busy,
              onChanged: (value) => value ? _turnOn() : _turnOff(),
            ),
            if (on)
              _SettingsRow(
                key: const ValueKey('settings-sync-status'),
                glyph: status.phase == SyncPhase.upToDate
                    ? OrbitGlyph.cloudCheck
                    : OrbitGlyph.info,
                title: syncPhaseLabel(l10n, status.phase),
                subtitle: [
                  if (detail != null) detail,
                  if (last != null)
                    l10n.syncLast(formatCheckedAt(last, l10n: l10n)),
                ].join('\n').nullIfEmpty,
                trailing: switch (status.phase) {
                  SyncPhase.notConnected => _action(
                      'settings-sync-connect',
                      l10n.syncConnect,
                      _connect,
                    ),
                  SyncPhase.paused => _action(
                      'settings-sync-resume',
                      l10n.syncResume,
                      () => unawaited(_engine.setPaused(false)),
                    ),
                  SyncPhase.needsAttention
                      when status.problem == SyncProblem.connection =>
                    _action(
                      'settings-sync-connect',
                      l10n.syncConnect,
                      _connect,
                    ),
                  SyncPhase.needsAttention => _action(
                      'settings-sync-retry',
                      l10n.actionTryAgain,
                      () => unawaited(_engine.syncNow()),
                    ),
                  _ => _action(
                      'settings-sync-pause',
                      l10n.syncPause,
                      () => _guard(() => _engine.setPaused(true)),
                    ),
                },
              )
            else if (_hasCopy)
              _SettingsRow(
                key: const ValueKey('settings-sync-delete-copy'),
                glyph: OrbitGlyph.trash,
                title: l10n.syncDeleteCopy,
                showChevron: false,
                onTap: _busy ? null : _deleteLeftCopy,
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CleanMetrics.rowHorizontalPadding,
            OrbitSpacing.two,
            CleanMetrics.rowHorizontalPadding,
            0,
          ),
          child: Text(
            !on
                ? l10n.syncSubtitle(deviceKind)
                : last == null
                    ? l10n.syncFirstWarning(deviceKind)
                    : l10n.syncSubtitle(deviceKind),
            key: const ValueKey('settings-sync-note'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: OrbitColors.textSecondary,
                  height: 1.38,
                ),
          ),
        ),
      ],
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.glyph,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.showChevron = true,
    this.busy = false,
    this.onTap,
  });

  final OrbitGlyph? glyph;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final bool showChevron;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CleanMetrics.rowMinHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: CleanMetrics.rowHorizontalPadding,
          vertical: subtitle == null ? CleanMetrics.rowVerticalPadding : 14,
        ),
        child: Row(
          children: [
            if (glyph != null) ...[
              OrbitIcon(
                glyph!,
                size: 21,
                color: OrbitColors.textPrimary,
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: OrbitColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: OrbitColors.textSecondary,
                        height: 1.38,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (busy)
              const Padding(
                padding: EdgeInsets.only(left: OrbitSpacing.two),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else ...[
              if (value != null) ...[
                const SizedBox(width: OrbitSpacing.two),
                Text(
                  value!,
                  style: orbitTabularStyle(
                    theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14.5,
                      color: OrbitColors.textSecondary,
                    ),
                  ),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: OrbitSpacing.two),
                trailing!,
              ],
              if (onTap != null && showChevron) ...[
                const SizedBox(width: 6),
                OrbitIcon(
                  OrbitGlyph.chevronRight,
                  size: 18,
                  color: OrbitColors.textSecondary.withOpacity(0.75),
                ),
              ],
            ],
          ],
        ),
      ),
    );
    if (onTap == null || busy) return content;
    return OrbitPressable(
      includeSemantics: false,
      scale: 0.985,
      onTap: onTap,
      child: content,
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.switchKey,
    required this.glyph,
    required this.title,
    required this.semanticsLabel,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.busy = false,
  });

  final Key switchKey;
  final OrbitGlyph glyph;
  final String title;
  final String semanticsLabel;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final interactive = enabled && !busy;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CleanMetrics.rowMinHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CleanMetrics.rowHorizontalPadding,
          vertical: 10,
        ),
        child: Row(
          children: [
            OrbitIcon(glyph, size: 21, color: OrbitColors.textPrimary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: OrbitColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: OrbitSpacing.two),
            Semantics(
              container: true,
              label: semanticsLabel,
              toggled: value,
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Switch(
                      key: switchKey,
                      value: value,
                      onChanged: interactive ? onChanged : null,
                      activeTrackColor: OrbitColors.settingsCta,
                      activeColor: OrbitColors.settingsCtaForeground,
                    ),
            ),
          ],
        ),
      ),
    );
    if (!interactive) return content;
    return OrbitPressable(
      includeSemantics: false,
      scale: 0.985,
      onTap: () => onChanged(!value),
      child: content,
    );
  }
}

/// Reference-style privacy toggle card: title and switch on the top row with a
/// short supporting description underneath.
class _SettingsPrivacyToggleCard extends StatelessWidget {
  const _SettingsPrivacyToggleCard({
    required this.switchKey,
    required this.title,
    required this.description,
    required this.semanticsLabel,
    required this.value,
    required this.onChanged,
    this.busy = false,
  });

  final Key switchKey;
  final String title;
  final String description;
  final String semanticsLabel;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(
        CleanMetrics.rowHorizontalPadding,
        14,
        CleanMetrics.rowHorizontalPadding,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    color: OrbitColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: OrbitSpacing.two),
              Semantics(
                container: true,
                label: semanticsLabel,
                toggled: value,
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Switch(
                        key: switchKey,
                        value: value,
                        onChanged: busy ? null : onChanged,
                        activeTrackColor: OrbitColors.settingsCta,
                        activeColor: OrbitColors.settingsCtaForeground,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13.5,
              height: 1.42,
              color: OrbitColors.textSecondary,
            ),
          ),
        ],
      ),
    );
    if (busy) return content;
    return OrbitPressable(
      includeSemantics: false,
      scale: 0.985,
      onTap: () => onChanged(!value),
      child: content,
    );
  }
}

class _PillOption<T> {
  const _PillOption({
    required this.value,
    required this.label,
    required this.key,
  });

  final T value;
  final String label;
  final Key key;
}

class _ReferenceSegmentedControl<T> extends StatelessWidget {
  const _ReferenceSegmentedControl({
    required this.options,
    required this.value,
    required this.onSelected,
    this.busy = false,
  });

  final List<_PillOption<T>> options;
  final T value;
  final ValueChanged<T> onSelected;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    final well = Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: OrbitColors.settingsWell,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: OrbitColors.settingsCardBorder),
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: OrbitColors.settingsCard,
          borderRadius: BorderRadius.circular(13),
        ),
        child: largeText
            ? Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final option in options) _segment(context, option),
                ],
              )
            : Row(
                children: [
                  for (final option in options)
                    Expanded(child: _segment(context, option)),
                ],
              ),
      ),
    );
    if (!busy) return well;
    return Row(
      children: [
        Expanded(child: well),
        const SizedBox(width: OrbitSpacing.two),
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ],
    );
  }

  Widget _segment(BuildContext context, _PillOption<T> option) {
    final selected = option.value == value;
    final enabled = !busy;
    final segment = AnimatedContainer(
      duration: OrbitMotion.duration(context, OrbitMotion.fast),
      curve: OrbitMotion.emphasized,
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            selected ? OrbitColors.settingsSegmentActive : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: selected
            ? Border.all(color: OrbitColors.settingsSegmentBorder)
            : null,
      ),
      child: Text(
        option.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 14.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? OrbitColors.textPrimary
                  : OrbitColors.textSecondary,
            ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      child: OrbitPressable(
        key: option.key,
        includeSemantics: false,
        scale: 0.985,
        borderRadius: BorderRadius.circular(10),
        onTap: enabled ? () => onSelected(option.value) : null,
        child: segment,
      ),
    );
  }
}
