import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get actionRetry => '重试';

  @override
  String get actionCancel => '取消';

  @override
  String get actionBack => '返回';

  @override
  String get actionDelete => '删除';

  @override
  String get actionRestore => '恢复';

  @override
  String get actionView => '查看';

  @override
  String get actionUndo => '撤销';

  @override
  String get actionCreate => '创建';

  @override
  String get actionRename => '重命名';

  @override
  String get actionDetails => '详细信息';

  @override
  String get actionUpdate => '更新';

  @override
  String get actionTryAgain => '重试';

  @override
  String get actionOk => '确定';

  @override
  String get actionStartOver => '重新开始';

  @override
  String get actionClose => '关闭';

  @override
  String get commonFolder => '文件夹';

  @override
  String get commonFile => '文件';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件夹',
    );
    return '$_temp0';
  }

  @override
  String get bootstrapOpeningSemantics => '正在打开您的保险库';

  @override
  String get bootstrapUnlocking => '正在解锁您的保险库';

  @override
  String get storageOpenFailureTitle => 'Orbit 无法打开应用存储';

  @override
  String get storageOpenFailureBody => '请释放一些空间或重启应用，然后重试。';

  @override
  String get shareAddFailed => '无法添加该文件。';

  @override
  String get addedToTransfers => '已添加到传输';

  @override
  String get bootstrapFailureTitle => 'Orbit 无法打开您的保险库';

  @override
  String get bootstrapRetrySemantics => '重试打开保险库';

  @override
  String get bootstrapStartOverSemantics => '重新开始并移除本地访问权限';

  @override
  String get bootstrapStartOverRemoveSemantics => '移除本地访问权限并重新开始';

  @override
  String get startOverTitle => '重新开始？';

  @override
  String get startOverDetailNoSession => '这会移除此设备上保存的密钥和 Telegram 会话数据。保险库文件会保留，直到您用短语恢复或清除应用存储。';

  @override
  String get startOverDetailWithSession => '这会删除此设备上该保险库的本地数据、已保存的密钥和 Telegram 会话数据。您以后可以用恢复短语恢复。';

  @override
  String get bootstrapFailureKeyRead => '无法读取已保存的保险库密钥。';

  @override
  String get bootstrapFailureVaultRead => '无法读取保险库文件。请重试。';

  @override
  String get bootstrapFailureTelegramNotReady => 'Telegram 尚未就绪。请重试。';

  @override
  String get bootstrapFailureGeneric => '打开保险库时出错。';

  @override
  String get bootstrapFailureVaultFolderMissing => '找不到本地保险库文件夹。';

  @override
  String get bootstrapFailureResetFailed => '无法重置本地保险库。';

  @override
  String get bootstrapFailureVaultNotFoundTelegram => '在您的 Telegram 频道中找不到此短语对应的备份。请检查短语和 Telegram 账号，然后点按“重试”。“重新开始”会创建新的保险库。';

  @override
  String get bootstrapFailureVaultNotFoundLocal => '在此设备上找不到此短语对应的保险库数据。如果该保险库已备份到 Telegram，请选择“重新开始”，先连接 Telegram，再进行恢复。';

  @override
  String get tabLibrary => '文件库';

  @override
  String get tabRecent => '最近';

  @override
  String get tabSettings => '设置';

  @override
  String updateBannerTitle(String version) {
    return 'Orbit $version 已可用';
  }

  @override
  String get updateBannerDismissTooltip => '忽略更新';

  @override
  String get transfersPillHint => '打开传输';

  @override
  String transfersPillLabel(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
    );
    return '正在上传 $_temp0 · $percent%';
  }

  @override
  String get settingsAppearanceSection => '外观';

  @override
  String get themeSystem => '系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String themeFollowingPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '正在跟随此$_temp0。选择浅色或深色可更改。';
  }

  @override
  String get themeDarkOn => 'Orbit 正在使用深色。';

  @override
  String get themeLightOn => 'Orbit 正在使用浅色。';

  @override
  String get themeSaveFailed => '无法保存外观。';

  @override
  String get settingsDynamicColorTitle => '动态颜色';

  @override
  String get settingsDynamicColorSubtitle => '在 Android 12 及更高版本上匹配壁纸颜色。';

  @override
  String get settingsDynamicColorSemantics => '来自壁纸的动态颜色';

  @override
  String get settingsLanguageSection => '语言';

  @override
  String get languageSystem => '系统';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageChineseSimplified => '简体中文';

  @override
  String get languageChineseTraditional => '繁體中文';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageSaveFailed => '无法保存语言。';

  @override
  String get settingsSecuritySection => '安全';

  @override
  String get recoveryPhraseTitle => '恢复短语';

  @override
  String get settingsRecoveryPhraseSubtitle => '显示或复制用于恢复此保险库的 24 个单词。';

  @override
  String get settingsLocalIndexTitle => '本地索引';

  @override
  String settingsLocalIndexSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '名称、大小和文件夹保存在此$_temp0上加密的 SQLCipher 数据库中。文件内容始终保持密封。';
  }

  @override
  String get settingsBackupSection => '备份';

  @override
  String get settingsBackupWifiTitle => '仅 Wi-Fi';

  @override
  String get settingsBackupWifiSubtitle => '仅在连接 Wi-Fi 时上传。';

  @override
  String get settingsBackupWifiSemantics => '仅通过 Wi-Fi 上传';

  @override
  String get settingsBackupChargingTitle => '仅充电时';

  @override
  String get settingsBackupChargingSubtitle => '仅在充电时上传。';

  @override
  String get settingsBackupChargingSemantics => '仅在充电时上传';

  @override
  String get settingsBackupCameraTitle => '相机文件夹';

  @override
  String get settingsBackupCameraNotSet => '未设置';

  @override
  String get settingsBackupCameraRemove => '移除';

  @override
  String get settingsTelegramBackupTitle => '备份到 Telegram';

  @override
  String get settingsTelegramBackupSubtitle => '将加密文件存储在您自己的私人频道中。恢复短语不变。';

  @override
  String get settingsTelegramConnectedTitle => 'Telegram 备份已连接';

  @override
  String get settingsTelegramConnectedSubtitle => '加密文件存储在您自己的 Telegram 私人频道中。';

  @override
  String get settingsTelegramConfirmTitle => '备份到 Telegram？';

  @override
  String get settingsTelegramConfirmBody => '您将使用手机号登录。Orbit 会创建一个私人频道，上传您的加密文件，并保留相同的恢复短语。';

  @override
  String get settingsTelegramConfirmAction => '继续';

  @override
  String get settingsTelegramProgressTitle => '正在备份到 Telegram';

  @override
  String get settingsTelegramProgressBody => '上传加密文件时，请保持应用打开。';

  @override
  String get settingsTelegramProgressPreparing => '正在准备备份...';

  @override
  String settingsTelegramProgressCount(int done, int total) {
    return '$done / $total 个加密分块';
  }

  @override
  String settingsTelegramMigrateFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '无法备份到 Telegram。您的保险库仍保存在此$_temp0上。请检查网络连接，然后重试。';
  }

  @override
  String get settingsDataSection => '数据';

  @override
  String get settingsTrashTitle => '回收站';

  @override
  String get settingsTrashSubtitle => '恢复项目或将其永久删除。';

  @override
  String get transfersTitle => '传输';

  @override
  String get settingsTransfersSubtitle => '查看上传、暂停或取消上传，以及查看已完成的文件。';

  @override
  String get settingsExportTitle => '导出解密文件';

  @override
  String get settingsExportSubtitleProgress => '正在将文件写入您选择的文件夹...';

  @override
  String get settingsExportSubtitle => '将每个文件以明文写入您选择的文件夹。';

  @override
  String get settingsVaultSection => '保险库';

  @override
  String get settingsHealthTitle => '健康状况';

  @override
  String get settingsHealthSubtitle => '验证已存储的分块仍可解密。';

  @override
  String get settingsAboutSection => '关于';

  @override
  String get settingsUpdatesTitle => '应用更新';

  @override
  String get settingsWhereFilesTitle => '文件存储位置';

  @override
  String settingsWhereFilesSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '本地保险库保存在此$_temp0上。在设置过程中或“设置”里连接 Telegram，即可将加密文件存储在您自己的频道中。';
  }

  @override
  String get settingsDesignGalleryTitle => '设计图库';

  @override
  String get settingsDesignGallerySubtitle => '颜色、字体、按钮、标签、磁贴和状态。';

  @override
  String get settingsSourceCodeTitle => '源代码';

  @override
  String get settingsMitTitle => 'MIT 许可证';

  @override
  String get settingsMitSubtitle => 'Orbit 以 MIT 许可证发布。完整文本包含在源代码仓库中。';

  @override
  String get settingsTelegramApiTitle => 'Telegram API';

  @override
  String get settingsTelegramApiSubtitle => 'Telegram 登录使用 Telegram API。Orbit 与 Telegram 没有关联，也未获其认可。';

  @override
  String get settingsSourceCopied => '源代码链接已复制。';

  @override
  String get folderPickerFailed => '无法打开文件夹选择器。';

  @override
  String exportFailedCount(int exported, String path) {
    return '已将 $exported 个文件导出到 $path。';
  }

  @override
  String exportFailedPartial(int exported, int failed) {
    return '已导出 $exported 个文件。$failed 个文件无法写入。';
  }

  @override
  String get exportVaultFailed => '无法导出保险库。';

  @override
  String get cameraFolderSaveFailed => '无法保存相机文件夹。';

  @override
  String get updateStatusCheck => '检查更新';

  @override
  String get updateStatusChecking => '正在检查...';

  @override
  String get updateStatusUpToDate => '您使用的是最新版本';

  @override
  String get updateStatusAvailableGeneric => '有可用更新';

  @override
  String updateStatusAvailableVersion(String version) {
    return '可更新到 $version';
  }

  @override
  String get updateStatusDownloading => '正在下载更新...';

  @override
  String get updateStatusDownloaded => '更新已下载';

  @override
  String get updateStatusAwaitingPermission => '允许安装应用以继续';

  @override
  String get updateStatusInstalling => '正在打开安装程序...';

  @override
  String get updateStatusError => '无法检查更新。点按重试。';

  @override
  String get updateSheetTitle => '更新 Orbit';

  @override
  String get updateWhatsNew => '新功能';

  @override
  String get updateHighlightsFallback => '错误修复和性能改进。';

  @override
  String updateVersionOnly(String version) {
    return '版本 $version';
  }

  @override
  String updateVersionFrom(String current, String version) {
    return '版本 $current → $version';
  }

  @override
  String get updateChecking => '正在检查更新...';

  @override
  String get updateUpToDate => '您使用的是最新版本。';

  @override
  String get updateCheckFailed => '无法检查更新。';

  @override
  String get updateCheckPrompt => '检查最新的 Orbit 版本。';

  @override
  String get updateReadyToInstall => '更新已准备好安装。';

  @override
  String get updateInstall => '安装';

  @override
  String get updatePermissionMessage => '请在下一个屏幕中允许 Orbit 安装应用，然后返回此处。安装会自动继续。';

  @override
  String get updatePermissionSettings => '打开权限设置';

  @override
  String get updateInstalling => '正在打开系统安装程序...';

  @override
  String get updateErrorFallback => '无法更新 Orbit。';

  @override
  String updateDownloading(String received) {
    return '正在下载... $received';
  }

  @override
  String updateDownloadProgress(int percent, String received, String total) {
    return '$percent% · $received / $total';
  }

  @override
  String get recoveryNoKey => '此设备上没有保存保险库密钥。';

  @override
  String get recoveryReadFailed => '无法读取保险库密钥。请重试。';

  @override
  String get recoveryReading => '正在读取...';

  @override
  String get recoveryConfirmReason => '显示您的恢复短语';

  @override
  String get recoveryNotConfirmed => 'Orbit 无法确认是您本人，因此短语保持隐藏。';

  @override
  String get recoveryShowButton => '显示恢复短语';

  @override
  String recoveryNeedWords(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': '设备',
        'pc': '设备',
        'other': '手机',
      },
    );
    return '您需要这些单词才能在其他$_temp0上打开保险库。Orbit 无法为您重置。';
  }

  @override
  String get recoveryCopied => '已复制恢复短语';

  @override
  String get recoveryCopy => '复制恢复短语';

  @override
  String get recoveryHide => '隐藏恢复短语';

  @override
  String get recoveryWarning => '任何拥有这 24 个单词的人都能读取您的保险库。请妥善保密，切勿分享。';

  @override
  String get onboardingCreateFailed => '无法创建保险库。请重试。';

  @override
  String get vaultLocationMessage => '选择 Orbit 存放加密保险库文件的位置。';

  @override
  String get vaultLocationChoose => '使用此文件夹';

  @override
  String get onboardingPhraseReadFailed => '无法读取该短语。请重试。';

  @override
  String get onboardingSaveKeyFailed => '无法保存保险库密钥。请重试。';

  @override
  String get restoreErrorWrongWordCount => '恢复短语有 24 个单词。请检查数量后重试。';

  @override
  String get restoreErrorUnknownWord => '其中有单词不在恢复单词表中。';

  @override
  String get restoreErrorBadChecksum => '这些单词不能组成有效的恢复短语。';

  @override
  String get welcomeTagline => '将文件私密地保存在您自己的 Telegram 账号中。一切始终加密。';

  @override
  String get welcomeNoAccount => '无需 Orbit 账号。没有 Orbit 服务器。';

  @override
  String get welcomeCreateVault => '创建保险库';

  @override
  String get welcomeCreatingVault => '正在创建保险库...';

  @override
  String get welcomeRestoreVault => '恢复保险库';

  @override
  String get welcomeTelegramSignIn => '使用 Telegram 登录';

  @override
  String get restoreBackTooltip => '返回欢迎页面';

  @override
  String get restoreTitle => '恢复保险库';

  @override
  String get restoreSubtitle => '输入您创建此保险库时保存的 24 个单词的恢复短语。';

  @override
  String get restorePhraseHelper => '24 个单词，以空格分隔。';

  @override
  String get restoringVault => '正在恢复保险库...';

  @override
  String get restoreTelegramConnectedDetail => 'Telegram 账号已连接。恢复即可打开您的保险库。';

  @override
  String get restoreTelegramConnectDetail => '保存在 Telegram 频道中？请先连接同一账号，然后输入短语。';

  @override
  String get restoreTelegramConnected => 'Telegram 已连接';

  @override
  String get restoreTelegramConnect => '连接 Telegram 账号';

  @override
  String get telegramConfirmTitle => '您已连接';

  @override
  String get telegramCreateVault => '创建新保险库';

  @override
  String get telegramCreatingVault => '正在创建保险库...';

  @override
  String get telegramCreateVaultHelper => '从头开始。';

  @override
  String get telegramRestoreExisting => '恢复现有保险库';

  @override
  String get telegramRestoreExistingHelper => '使用您的 24 个单词恢复短语。';

  @override
  String get telegramFilledFromClipboard => '已从剪贴板填入。';

  @override
  String get telegramBrowserFailed => '无法打开浏览器。请访问 my.telegram.org/apps';

  @override
  String get telegramCouldNotContinue => '无法连接到 Telegram。请重试。';

  @override
  String get telegramEnterApiId => '请输入有效的 API ID。';

  @override
  String get telegramEnterApiHash => '请输入您的 API hash。';

  @override
  String get telegramMissingCredentials => '无法开始登录。请重试。';

  @override
  String get telegramSaveCredentialsFailed => '无法保存您的 Telegram 登录信息。请重试。';

  @override
  String get telegramEnterPhone => '请输入您的手机号。';

  @override
  String get telegramEnterCode => '请输入 Telegram 发送的验证码。';

  @override
  String get telegramCodeResent => '验证码已重新发送。请查看 Telegram。';

  @override
  String get telegramEnterPassword => '请输入您的密码。';

  @override
  String get telegramOtherDeviceTitle => '使用其他方式登录';

  @override
  String get telegramOtherDeviceMessage => '暂不支持二维码登录。请返回并使用手机验证码登录。';

  @override
  String get telegramRegistrationTitle => '需要注册';

  @override
  String get telegramRegistrationMessage => 'Telegram 要求注册此号码。此版本无法完成注册。请返回并尝试其他号码。';

  @override
  String get telegramFinishingSignIn => '正在完成登录...';

  @override
  String get telegramSignInEndedTitle => 'Telegram 登录已结束';

  @override
  String get telegramSignInEndedMessage => '此次登录已结束。请返回并重试。';

  @override
  String get telegramConnecting => '正在连接 Telegram...';

  @override
  String get telegramCredentialsSubtitle => '输入您自己的 Telegram 应用信息以继续。';

  @override
  String get telegramLegalDisclosure => 'Orbit 与 Telegram 没有关联。';

  @override
  String get telegramOpenApiPage => '打开 my.telegram.org';

  @override
  String get telegramApiSteps => '1. 在浏览器中登录。\n2. 打开 API development tools 并创建应用。\n3. 复制 API ID，再复制 API hash。返回后 Orbit 会自动填入。';

  @override
  String get telegramApiIdLabel => 'API ID';

  @override
  String get telegramApiHashLabel => 'API Hash';

  @override
  String get telegramApiFreeNote => '可在 my.telegram.org 为您自己的应用免费获取';

  @override
  String get telegramContinue => '继续';

  @override
  String get telegramPhoneTitle => '输入您的手机号';

  @override
  String get telegramPhoneSubtitle => 'Telegram 会向此号码发送验证码。';

  @override
  String get telegramPhoneLabel => '手机号';

  @override
  String get telegramCountryCode => '国家/地区代码';

  @override
  String get telegramCountrySearch => '搜索国家/地区或代码';

  @override
  String get telegramSendCode => '发送验证码';

  @override
  String get telegramCodeTitle => '输入验证码';

  @override
  String get telegramCodeSubtitle => '输入 Telegram 发送给您的验证码。';

  @override
  String get telegramCodeLabel => '验证码';

  @override
  String get telegramResendCode => '重新发送验证码';

  @override
  String get telegramVerifyCode => '验证';

  @override
  String get telegramPasswordTitle => '输入您的密码';

  @override
  String get telegramPasswordSubtitle => '您的账号设有两步验证密码。';

  @override
  String telegramPasswordHint(String hint) {
    return '提示：$hint';
  }

  @override
  String get telegramPasswordLabel => '密码';

  @override
  String get telegramSignInButton => '登录';

  @override
  String get telegramConnectingButton => '正在连接...';

  @override
  String get libraryImportTooltip => '导入文件';

  @override
  String get libraryImport => '导入';

  @override
  String get libraryLoadMoreFailed => '无法加载更多。点按重试。';

  @override
  String get libraryOptionsTooltip => '文件库选项';

  @override
  String get libraryNewFolder => '新建文件夹';

  @override
  String get libraryRewindThisFolder => '回溯此文件夹';

  @override
  String get librarySearchTooltip => '搜索';

  @override
  String get librarySearchPlaceholder => '搜索文件';

  @override
  String libraryEncryptedOnPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '已在此$_temp0上加密';
  }

  @override
  String libraryEncryptedSemantics(String device, String files, String folders) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '已在此$_temp0上加密，$files，$folders。打开健康状况。';
  }

  @override
  String libraryCategorySemantics(String label, String count, String page) {
    return '$label，$count。打开“$page”页面。';
  }

  @override
  String get homeCategoriesTitle => '类别';

  @override
  String get homeViewAll => '查看全部';

  @override
  String get homeCategoryApps => '应用';

  @override
  String get homeCollectionsTitle => '合集';

  @override
  String get homeSafeFolder => '安全文件夹';

  @override
  String get homeSafeFolderSoon => '安全文件夹即将推出';

  @override
  String get libraryShowListTooltip => '显示列表';

  @override
  String get libraryShowGridTooltip => '显示网格';

  @override
  String get libraryVaultOpenFailed => '无法打开已保存的保险库。';

  @override
  String get libraryLoadFailed => '无法加载文件库。';

  @override
  String get libraryEmptyTitle => '这里还没有内容';

  @override
  String libraryEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '点按“导入”添加文件。文件在存储前会先在此$_temp0上加密，因此您的文件夹仅此设备可见。';
  }

  @override
  String libraryMoreActionsTooltip(String name) {
    return '$name 的更多操作';
  }

  @override
  String get librarySaveCopy => '保存副本';

  @override
  String get libraryRenameNameLabel => '名称';

  @override
  String get libraryRenamed => '已重命名。';

  @override
  String get libraryRenameFailed => '无法重命名该项目。';

  @override
  String get librarySaveCopyDialogTitle => '将副本保存到';

  @override
  String librarySaved(String name) {
    return '已保存 $name。';
  }

  @override
  String get librarySaveFailed => '无法保存该文件。';

  @override
  String get libraryFilePickerFailed => '无法打开文件选择器。';

  @override
  String get libraryCouldNotReadFile => '无法读取该文件。';

  @override
  String libraryAddedFiles(int added) {
    return '已将 $added 个文件添加到传输';
  }

  @override
  String libraryAddedSomeFiles(int added, int total) {
    return '已将 $added / $total 个文件添加到传输';
  }

  @override
  String get libraryFolderNameLabel => '文件夹名称';

  @override
  String get libraryFolderCreated => '文件夹已创建。';

  @override
  String get libraryFolderCreateFailed => '无法创建文件夹。';

  @override
  String get movedToTrash => '已移到回收站。';

  @override
  String get libraryDeleteFailed => '无法删除该项目。';

  @override
  String libraryRestored(String name) {
    return '已恢复 $name。';
  }

  @override
  String get libraryRestoreFailed => '无法恢复该项目。';

  @override
  String get detailsType => '类型';

  @override
  String get detailsSize => '大小';

  @override
  String get detailsLocation => '位置';

  @override
  String get detailsModified => '修改时间';

  @override
  String get detailsStored => '存储';

  @override
  String get detailsEncryptedBeforeStorage => '存储前已加密';

  @override
  String detailsFileType(String type) {
    return '$type 文件';
  }

  @override
  String get categoryLoadFailedTitle => '无法加载文件';

  @override
  String categoryLoadFailedBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '无法读取此$_temp0上的文件库。请重试。';
  }

  @override
  String get categoryBackToLibrary => '返回文件库';

  @override
  String get categoryEmptyBody => '所有文件夹中属于此类别的文件会显示在这里，最新的在最前。';

  @override
  String get categoryEmptyImages => '还没有图片';

  @override
  String get categoryEmptyVideos => '还没有视频';

  @override
  String get categoryEmptyAudio => '还没有音频';

  @override
  String get categoryEmptyDocuments => '还没有文档';

  @override
  String get categoryEmptyOther => '还没有其他文件';

  @override
  String get categoryEmptyAll => '还没有文件';

  @override
  String get categoryToday => '今天';

  @override
  String get categoryYesterday => '昨天';

  @override
  String get recentEarlier => '更早';

  @override
  String daysAgo(int days) {
    return '$days 天前';
  }

  @override
  String get monthJan => '1月';

  @override
  String get monthFeb => '2月';

  @override
  String get monthMar => '3月';

  @override
  String get monthApr => '4月';

  @override
  String get monthMay => '5月';

  @override
  String get monthJun => '6月';

  @override
  String get monthJul => '7月';

  @override
  String get monthAug => '8月';

  @override
  String get monthSep => '9月';

  @override
  String get monthOct => '10月';

  @override
  String get monthNov => '11月';

  @override
  String get monthDec => '12月';

  @override
  String get weekdayMonShort => '周一';

  @override
  String get weekdayTueShort => '周二';

  @override
  String get weekdayWedShort => '周三';

  @override
  String get weekdayThuShort => '周四';

  @override
  String get weekdayFriShort => '周五';

  @override
  String get weekdaySatShort => '周六';

  @override
  String get weekdaySunShort => '周日';

  @override
  String get recentLoadFailed => '无法加载最近的文件。';

  @override
  String get recentEmptyTitle => '没有最近的文件';

  @override
  String get recentEmptyBody => '您导入到任何文件夹的文件都会显示在这里，最新的在最前。';

  @override
  String get recentBrowseLibrary => '浏览文件库';

  @override
  String get searchHint => '搜索名称';

  @override
  String get searchClearTooltip => '清除搜索';

  @override
  String get searchEmptyTitle => '搜索您的保险库';

  @override
  String searchEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '输入名称进行搜索。匹配过程只在此$_temp0上进行。';
  }

  @override
  String get searchRecent => '最近搜索';

  @override
  String get searchSuggestionsTitle => '您可能在找';

  @override
  String get searchFiltersTitle => '筛选';

  @override
  String get searchByNameOnly => '仅按名称搜索';

  @override
  String get utilitiesTitle => '实用工具';

  @override
  String get searchFailedTitle => '无法搜索。';

  @override
  String get searchFailedBody => '请稍后重试。';

  @override
  String get searchNoMatchesTitle => '没有匹配项。';

  @override
  String get searchNoMatchesBody => '请尝试更短的开头或其他名称。';

  @override
  String get trashLoadFailed => '无法加载回收站。';

  @override
  String get trashEmptyTitle => '回收站为空。';

  @override
  String get trashEmptyBody => '已删除的文件会留在这里，直到您恢复或永久删除它们。';

  @override
  String get trashPurge => '彻底删除';

  @override
  String get trashDeleteConfirmTitle => '永久删除？';

  @override
  String get deleteConfirmTitle => '移到回收站？';

  @override
  String get deleteConfirmAction => '移到回收站';

  @override
  String deleteConfirmSingleBody(String name) {
    return '$name 将被移到回收站。您以后可以恢复。';
  }

  @override
  String deleteConfirmManyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目将被移到回收站。您以后可以恢复。',
    );
    return '$_temp0';
  }

  @override
  String get exportConfirmTitle => '导出解密文件？';

  @override
  String get exportConfirmBody => '每个文件都会以明文写入您选择的文件夹。该解密副本会留在保险库之外，直到您将其删除。';

  @override
  String get exportConfirmAction => '选择文件夹';

  @override
  String get cameraFolderRemoveConfirmTitle => '移除相机文件夹？';

  @override
  String cameraFolderRemoveConfirmBody(String path) {
    return '$path 将停止自动导入。';
  }

  @override
  String get cancelUploadConfirmTitle => '取消上传？';

  @override
  String cancelUploadConfirmBody(String name) {
    return '$name 将停止上传，未完成的传输数据会被丢弃。';
  }

  @override
  String trashDeleteConfirmBody(String name) {
    return '$name 及其中的所有内容将被删除。此操作无法撤销。';
  }

  @override
  String trashDeleted(String name) {
    return '已删除 $name。';
  }

  @override
  String get trashPurgeFailed => '无法彻底删除该项目。';

  @override
  String get rewindTitle => '回溯';

  @override
  String get rewindLoadFailed => '无法加载历史记录。';

  @override
  String get rewindEmptyTitle => '还没有历史记录。';

  @override
  String get rewindEmptyBody => '您对此文件夹所做的更改会显示在这里。';

  @override
  String get rewindNothingAtTime => '此时该文件夹中没有任何内容。';

  @override
  String get rewindRestoreName => '恢复名称';

  @override
  String get rewindDeleted => '已删除';

  @override
  String rewindRenamedTo(String name) {
    return '已重命名为 $name。';
  }

  @override
  String get rewindRenameFailed => '无法重命名该项目。';

  @override
  String get healthRepairNone => '没有可修复的分块。校验数据可能缺失或已损坏。';

  @override
  String get healthRepairedOne => '已通过校验数据修复 1 个分块。';

  @override
  String healthRepairedMany(int count) {
    return '已通过校验数据修复 $count 个分块。';
  }

  @override
  String get healthRepairFailed => '无法完成修复。请重试。';

  @override
  String get healthUnknownFile => '未知文件';

  @override
  String get healthScanningButton => '正在扫描...';

  @override
  String get healthScanAgain => '重新扫描';

  @override
  String get healthPartsChecked => '已检查的分块';

  @override
  String get healthMissing => '缺失';

  @override
  String get healthUnreadable => '无法读取';

  @override
  String get healthMissingStatus => '缺失';

  @override
  String get healthUnreadableStatus => '无法读取';

  @override
  String get healthIssuesSection => '问题';

  @override
  String get healthParityInfo => 'Orbit 会为多分块文件存储校验数据。修复时会用剩余分块和校验数据重建缺失的分块。如果校验数据缺失或丢失的分块过多，Orbit 会如实提示且不做任何更改。';

  @override
  String get healthRepairing => '正在修复...';

  @override
  String get healthRepairButton => '修复缺失的分块';

  @override
  String get healthStatusFailed => '无法完成扫描。请重试。';

  @override
  String get healthStatusChecking => '正在检查已存储的分块...';

  @override
  String get healthStatusNotChecked => '尚未检查。';

  @override
  String get healthStatusNothingToCheck => '暂无可检查的内容。';

  @override
  String get healthStatusAllIntact => '所有已检查的分块均完好。';

  @override
  String get healthStatusOneNeedsAttention => '1 个分块需要注意。';

  @override
  String healthStatusManyNeedAttention(int count) {
    return '$count 个分块需要注意。';
  }

  @override
  String get healthLastCheckedReading => '仅读取本地密文。';

  @override
  String get healthLastCheckedImportThenScan => '请先导入文件，再重新扫描。';

  @override
  String healthLastChecked(String time) {
    return '上次检查：$time';
  }

  @override
  String get healthRingSemanticsNoParts => '保险库健康状况，尚未检查任何分块';

  @override
  String healthRingSemanticsPercent(int percent) {
    return '保险库健康状况，已验证 $percent%';
  }

  @override
  String get healthVerified => '已验证';

  @override
  String healthPartStatus(int number, String status) {
    return '分块 $number · $status';
  }

  @override
  String healthPartStatusWithDetail(int number, String status, String detail) {
    return '分块 $number · $status · $detail';
  }

  @override
  String get viewerOpenFailed => '无法打开此文件。';

  @override
  String get viewerOpeningFile => '正在打开文件';

  @override
  String get viewerShowImageFailed => '无法显示此图片。';

  @override
  String get viewerReadFileFailed => '无法读取此文件。';

  @override
  String get viewerBinaryTooBigTitle => '此文件过大，无法预览';

  @override
  String viewerBinaryTooBigBody(String size) {
    return '这是二进制文件（$size），没有可读内容可显示。请保存副本，用其他应用打开。';
  }

  @override
  String get viewerReadingDocument => '正在读取文档';

  @override
  String get viewerPreviousImage => '上一张图片';

  @override
  String get viewerNextImage => '下一张图片';

  @override
  String get viewerDoubleTapZoom => '双击可缩放';

  @override
  String get viewerResetZoom => '重置缩放';

  @override
  String viewerPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String viewerPageSemantics(int current, int total, String name) {
    return '第 $current 张图片，共 $total 张，$name';
  }

  @override
  String get viewerDeleteFailed => '无法删除该文件。';

  @override
  String get viewerRestoreFailed => '无法恢复该文件。';

  @override
  String transfersActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个进行中',
    );
    return '$_temp0';
  }

  @override
  String get transfersLoadFailed => '无法加载传输。';

  @override
  String get transfersEmptyTitle => '没有正在传输的内容';

  @override
  String get transfersEmptyBody => '您导入的文件会显示在这里。上传在 Orbit 打开时进行，离开此屏幕也会保留进度。';

  @override
  String get transfersBrowseLibrary => '浏览文件库';

  @override
  String get transfersActionUnavailable => '该操作目前不可用。';

  @override
  String get transfersCompletedSection => '已完成';

  @override
  String get transfersPreparing => '正在准备';

  @override
  String get transfersStateUploading => '正在上传';

  @override
  String get transfersStateWaiting => '等待中';

  @override
  String get transfersStatePaused => '已暂停';

  @override
  String get transfersStateFailed => '失败';

  @override
  String get transfersStateComplete => '完成';

  @override
  String get transfersStateCancelled => '已取消';

  @override
  String get transfersEstimating => '正在估算';

  @override
  String transfersSpeedLeft(String speed, String eta) {
    return '$speed · 剩余 $eta';
  }

  @override
  String transfersPartsProgress(int done, int total) {
    return '$done / $total 个分块';
  }

  @override
  String transfersBytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get transfersPausing => '正在暂停…';

  @override
  String get transfersResuming => '正在继续…';

  @override
  String get transfersCancelling => '正在取消…';

  @override
  String get transfersRetrying => '正在重试…';

  @override
  String get transfersPrioritizing => '正在优先处理…';

  @override
  String get transferPause => '暂停';

  @override
  String get transferResume => '继续';

  @override
  String get transferPrioritize => '优先';

  @override
  String transferCancelSemantics(String name) {
    return '取消上传 $name';
  }

  @override
  String transferPauseSemantics(String name) {
    return '暂停上传 $name';
  }

  @override
  String transferPrioritizeSemantics(String name) {
    return '优先上传 $name';
  }

  @override
  String transferResumeSemantics(String name) {
    return '继续上传 $name';
  }

  @override
  String transferRetrySemantics(String name) {
    return '重试上传 $name';
  }

  @override
  String get filterAll => '全部';

  @override
  String get filterImages => '图片';

  @override
  String get filterVideos => '视频';

  @override
  String get filterAudio => '音频';

  @override
  String get filterDocuments => '文档';

  @override
  String get filterOther => '其他';

  @override
  String get settingsOcrTitle => '设备端 OCR';

  @override
  String settingsOcrSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '在此$_temp0上识别照片和 PDF 中的文字。文字和标签保存在您的加密数据库中，不会发送到服务器。';
  }

  @override
  String get settingsOcrSemantics => '设备端 OCR';

  @override
  String get settingsOcrSaveFailed => '无法保存 OCR 设置。';

  @override
  String get settingsResilienceSection => '容错';

  @override
  String get settingsResilientTitle => '容错模式';

  @override
  String get settingsResilientSubtitle => '在第二个 Telegram 私人频道中存储加密校验分片，以便重建缺失的分块。适用于使用 Telegram 备份的保险库。重新打开保险库后生效。';

  @override
  String get settingsResilientSemantics => '容错模式';

  @override
  String get settingsResilientSaveFailed => '无法保存容错模式设置。';

  @override
  String get viewerOcrTooltip => '识别文字';

  @override
  String get ocrSheetTitle => '设备端 OCR';

  @override
  String ocrNotice(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '在此$_temp0上运行。识别出的文字和标签保存在您加密的保险库数据库中。';
  }

  @override
  String get ocrScanning => '正在此设备上读取文字...';

  @override
  String get ocrUnavailable => '此设备不支持设备端 OCR。';

  @override
  String get ocrFailed => '无法从此文件读取文字。';

  @override
  String get ocrEmpty => '此文件中未找到文字。';

  @override
  String get ocrBusy => 'OCR 已在运行。';

  @override
  String get ocrRecognizedText => '识别出的文字';

  @override
  String get ocrTagsLabel => '标签';

  @override
  String get ocrTagFieldHint => '添加标签';

  @override
  String get ocrTagAddTooltip => '添加标签';

  @override
  String ocrRemoveTagSemantics(String tag) {
    return '移除标签 $tag';
  }

  @override
  String get ocrScanAgain => '重新扫描';

  @override
  String ocrSaveFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '无法在此$_temp0上保存标签。';
  }

  @override
  String get ocrSave => '保存';

  @override
  String ocrSaved(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '已保存在此$_temp0上。';
  }

  @override
  String get actionMove => '移动';

  @override
  String get actionCopy => '复制';

  @override
  String get actionShare => '分享';

  @override
  String get actionOpen => '打开';

  @override
  String get actionOpenWith => '打开方式';

  @override
  String get actionHistory => '历史记录';

  @override
  String get actionFavorite => '收藏';

  @override
  String get actionHide => '归档';

  @override
  String get actionCompress => '压缩';

  @override
  String get actionSelectAll => '全选';

  @override
  String get actionClearAll => '全部清除';

  @override
  String get actionCloseSelection => '关闭选择';

  @override
  String get actionUnlock => '解锁';

  @override
  String get actionGo => '前往';

  @override
  String get actionDone => '完成';

  @override
  String get actionClear => '清除';

  @override
  String selectionCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String commonVaultPath(String path) {
    return '保险库 / $path';
  }

  @override
  String libraryLocationPath(String path) {
    return '文件库 / $path';
  }

  @override
  String get detailsCreated => '创建时间';

  @override
  String get sidebarQuickAccess => '快速访问';

  @override
  String get favoritesTitle => '收藏';

  @override
  String get sidebarCategories => '类别';

  @override
  String get hiddenItemsTitle => '归档';

  @override
  String get storageTitle => '存储空间';

  @override
  String get sidebarRecentFolders => '最近的文件夹';

  @override
  String hiddenItemShown(String name) {
    return '$name 已回到文件库。';
  }

  @override
  String get hiddenUnhideFailed => '无法从归档中恢复该项目。';

  @override
  String get hiddenEmptyTitle => '归档为空';

  @override
  String get hiddenEmptyBody => '您从文件库移到归档的项目会列在这里。';

  @override
  String get favoritesEmptyTitle => '还没有收藏';

  @override
  String get favoritesEmptyBody => '为文件和文件夹加星标，即可在这里找到它们。';

  @override
  String get hiddenUnhideButton => '取消归档';

  @override
  String get hiddenItemSubtitle => '已归档';

  @override
  String get libraryHideFromLibrary => '移到归档';

  @override
  String get historyOpFolderCreated => '文件夹已创建';

  @override
  String get historyOpVersionAdded => '已添加版本';

  @override
  String get historyOpFileAdded => '已添加文件';

  @override
  String historyOpAdded(String name) {
    return '已添加 $name';
  }

  @override
  String get historyOpRenamed => '已重命名';

  @override
  String historyOpRenamedTo(String name) {
    return '已重命名为 $name';
  }

  @override
  String get historyOpMoved => '已移动';

  @override
  String get historyOpMovedToTrashLower => '已移到回收站';

  @override
  String get historyOpMovedToTrash => '已移到回收站';

  @override
  String get historyOpRestored => '已恢复';

  @override
  String get historyOpRestoredFromTrash => '已从回收站恢复';

  @override
  String get historyOpPermanentlyDeleted => '已永久删除';

  @override
  String get historyOpDeletedPermanently => '已永久删除';

  @override
  String get historyOpCreatedFolder => '已创建文件夹';

  @override
  String get historyOpImportedFile => '已导入文件';

  @override
  String get historyLoadFailedTitle => '无法加载历史记录';

  @override
  String get historyEmptyTitle => '还没有历史记录';

  @override
  String get historyEmptyBody => '对此项目的更改会显示在这里。';

  @override
  String get favoriteRemove => '从收藏中移除';

  @override
  String get favoriteAdd => '添加到收藏';

  @override
  String get favoriteRemoveShort => '取消收藏';

  @override
  String get libraryBrowseArchive => '浏览压缩包';

  @override
  String get batchRenameTitle => '批量重命名';

  @override
  String batchSelected(int count) {
    return '已选择 $count 个项目';
  }

  @override
  String get batchPrefixLabel => '前缀';

  @override
  String get batchSuffixLabel => '后缀';

  @override
  String get batchAddNumbering => '添加编号';

  @override
  String get batchStartAtLabel => '起始编号';

  @override
  String batchRenamedMany(int count) {
    return '已重命名 $count 个项目。';
  }

  @override
  String get batchRenameFailed => '无法重命名这些项目。';

  @override
  String movedCountToTrash(int count) {
    return '已将 $count 个项目移到回收站。';
  }

  @override
  String restoredCountItems(int count) {
    return '已恢复 $count 个项目。';
  }

  @override
  String get hiddenFromLibrary => '已移到归档。';

  @override
  String hiddenCountItems(int count) {
    return '已将 $count 个项目移到归档。';
  }

  @override
  String get libraryHideFailed => '无法将该项目移到归档。';

  @override
  String get favoriteAdded => '已添加到收藏。';

  @override
  String get favoriteRemoved => '已从收藏中移除。';

  @override
  String get favoriteUpdateFailed => '无法更新收藏。';

  @override
  String get shareOutsideTitle => '分享到 Orbit 之外？';

  @override
  String shareCountTitle(int count) {
    return '分享 $count 个文件？';
  }

  @override
  String shareCountOutsideTitle(int count) {
    return '将 $count 个文件分享到 Orbit 之外？';
  }

  @override
  String get openOutsideTitle => '在 Orbit 之外打开？';

  @override
  String get outboundConfirmBody => 'Orbit 会将明文副本解密到临时文件夹，以便其他应用读取。该明文在保险库之外期间不受 Orbit 加密保护。';

  @override
  String recentShareConfirmBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '这会将明文副本解密到 Orbit 的临时应用存储，其他应用可以在那里读取。副本保留在此$_temp0上。';
  }

  @override
  String get shareSelectFiles => '请选择要分享的文件。';

  @override
  String get shareUnavailable => '目前无法分享。';

  @override
  String get shareFilesFailed => '无法分享这些文件。';

  @override
  String get openFileNoApp => '没有应用可以打开该文件。';

  @override
  String get openFileFailed => '无法打开该文件。';

  @override
  String get shareFileFailed => '无法分享该文件。';

  @override
  String get compressProgressSingle => '正在压缩…';

  @override
  String compressProgressMany(int count) {
    return '正在压缩 $count 个项目…';
  }

  @override
  String compressCreated(String name) {
    return '已创建 $name。';
  }

  @override
  String get compressFailed => '无法创建 ZIP 压缩包。';

  @override
  String libraryMovedToFolder(String name) {
    return '已移到 $name。';
  }

  @override
  String get libraryMoveFailed => '无法移动该项目。';

  @override
  String get libraryFolderUnavailable => '该文件夹已不可用。';

  @override
  String get pickerMoveToTitle => '移动到';

  @override
  String get pickerCopyToTitle => '复制到';

  @override
  String get pickerMoveHere => '移动到此处';

  @override
  String get pickerCopyHere => '复制到此处';

  @override
  String get pickerNoFolders => '此处没有文件夹';

  @override
  String get pickerLoadFailed => '无法加载文件夹。';

  @override
  String pickerMovedOne(String destination) {
    return '已将 1 个项目移到 $destination。';
  }

  @override
  String pickerMovedMany(int count, String destination) {
    return '已将 $count 个项目移到 $destination。';
  }

  @override
  String pickerCopiedOne(String destination) {
    return '已将 1 个项目复制到 $destination。';
  }

  @override
  String pickerCopiedMany(int count, String destination) {
    return '已将 $count 个项目复制到 $destination。';
  }

  @override
  String get pickerMoveFailed => '无法移动这些项目。';

  @override
  String get pickerCopyFailed => '无法复制这些项目。';

  @override
  String get archiveEmptyTitle => '空压缩包';

  @override
  String get archiveEmptyBody => '此 ZIP 文件中没有可解压的条目。';

  @override
  String get archiveExtractionComplete => '解压完成';

  @override
  String archiveMoreErrors(int count) {
    return '还有 $count 个';
  }

  @override
  String get archiveOpenLibrary => '打开文件库';

  @override
  String get archiveOpenFailedTitle => '无法打开压缩包';

  @override
  String get archiveReadFailed => '无法读取此压缩包。';

  @override
  String archiveExtractingProgress(int done, int total) {
    return '正在解压 $done/$total';
  }

  @override
  String get archiveExtracting => '正在解压…';

  @override
  String get archiveExtractAll => '全部解压';

  @override
  String archiveEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个条目',
    );
    return '$_temp0';
  }

  @override
  String archiveExtractedSummary(String files, String folders) {
    return '已解压 $files和 $folders。';
  }

  @override
  String archiveSkippedSummary(String entries) {
    return '已跳过 $entries。';
  }

  @override
  String archiveMoreErrorsInline(int count) {
    return '（还有 $count 个）';
  }

  @override
  String get storageEmptyTitle => '尚未使用存储空间';

  @override
  String get storageEmptyBody => '您添加的文件会显示在这里，包括大小、文件夹和重复项。';

  @override
  String get storageLoadFailed => '无法加载存储详情。';

  @override
  String get storageStoredInVault => '已存储在您的保险库中';

  @override
  String get storageInTrash => '在回收站中';

  @override
  String get storageInTrashSubtitle => '已删除的文件会保留到清空回收站为止。';

  @override
  String get storageByCategory => '按类别';

  @override
  String get storageByFolder => '按文件夹';

  @override
  String get storageNoLiveFolders => '还没有使用中的文件夹。';

  @override
  String get storageVaultRoot => '保险库根目录';

  @override
  String get storageLargestFiles => '最大的文件';

  @override
  String get storageNoFiles => '还没有文件。';

  @override
  String get storageDuplicates => '重复项';

  @override
  String get storageNoDuplicates => '没有重复文件。';

  @override
  String storageCopiesEach(int count, String size) {
    return '$count 个副本 · 每个 $size';
  }

  @override
  String storageReclaim(String size) {
    return '可释放 $size';
  }

  @override
  String get tagsRenameTitle => '重命名标签';

  @override
  String get tagsTagNameLabel => '标签名称';

  @override
  String get tagsNameEmpty => '标签名称不能为空。';

  @override
  String get tagsRenamed => '标签已重命名。';

  @override
  String get tagsNothingToRename => '没有可重命名的内容。';

  @override
  String get tagsRenameFailed => '无法重命名该标签。';

  @override
  String get tagsDeleteConfirmTitle => '删除标签？';

  @override
  String tagsDeleteConfirmBody(String files) {
    return '从 $files中移除此标签？文件会保留在您的保险库中。';
  }

  @override
  String get tagsDeleted => '标签已删除。';

  @override
  String get tagsDeleteFailed => '无法删除该标签。';

  @override
  String tagsFilesSheetTitle(String tag) {
    return '带有标签“$tag”的文件';
  }

  @override
  String get tagsFilesLoadFailed => '无法加载此标签的文件。';

  @override
  String get tagsFilesEmpty => '未找到带有此标签的文件。';

  @override
  String get tagsSearchHint => '搜索标签';

  @override
  String get tagsLoadFailed => '无法加载标签。';

  @override
  String get tagsEmptyTitle => '还没有标签';

  @override
  String get tagsEmptyBody => '由 OCR 创建或添加到文件的标签会显示在这里。';

  @override
  String get tagsNoMatchesTitle => '没有匹配的标签';

  @override
  String get tagsNoMatchesBody => '请尝试更短的搜索词。';

  @override
  String get tagsDeleteTooltip => '删除标签';

  @override
  String get searchThisFolder => '此文件夹';

  @override
  String get searchDateAny => '任何日期';

  @override
  String get searchDateWeek => '本周';

  @override
  String get searchSizeAny => '任何大小';

  @override
  String get searchSizeSmall => '小';

  @override
  String get searchSizeLarge => '大';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个结果',
    );
    return '$_temp0';
  }

  @override
  String get searchFirstResultsHint => '显示前 200 个结果';

  @override
  String get trashEmptyAction => '清空回收站';

  @override
  String get trashEmptyConfirmTitle => '清空回收站？';

  @override
  String trashEmptyConfirmBody(String items) {
    return '永久删除 $items？此操作无法撤销。';
  }

  @override
  String trashPurgeSelectedBody(int count) {
    return '永久删除 $count 个项目？此操作无法撤销。';
  }

  @override
  String get trashEmptied => '回收站已清空。';

  @override
  String get trashEmptyFailed => '无法清空回收站。';

  @override
  String trashDeletedCount(int count) {
    return '已删除 $count 个项目。';
  }

  @override
  String get viewerActionsSyncNote => '更改会同步到您的加密保险库。';

  @override
  String get viewerDetailsFormat => '格式';

  @override
  String get viewerDetailsUnavailable => '不可用';

  @override
  String get viewerDetailsReading => '正在读取…';

  @override
  String get viewerDetailsDimensions => '尺寸';

  @override
  String get viewerSettingsTitle => '查看器设置';

  @override
  String viewerThumbnailSemantics(int current, int total, String name) {
    return '显示第 $current 张图片，共 $total 张，$name';
  }

  @override
  String get viewerSettingsTooltip => '查看器设置';

  @override
  String get viewerFilmstripTitle => '缩略图条';

  @override
  String get viewerFilmstripBody => '在操作栏上方显示相邻缩略图。';

  @override
  String get viewerAutoplayTitle => '自动播放视频';

  @override
  String get viewerAutoplayBody => '打开视频后立即播放。';

  @override
  String get viewerLoopTitle => '循环播放视频';

  @override
  String get viewerLoopBody => '视频结束后重新播放。';

  @override
  String get viewerSettingsSaveFailed => '无法保存查看器设置。';

  @override
  String get viewerFileStillSafeInVault => '文件仍安全地保存在您的保险库中。';

  @override
  String get viewerNoMatches => '没有匹配项';

  @override
  String get findPreviousMatch => '上一个匹配项';

  @override
  String get findNextMatch => '下一个匹配项';

  @override
  String get viewerRotateTooltip => '旋转';

  @override
  String get viewerMoreTooltip => '更多';

  @override
  String get viewerOpenAsPlaintextTitle => '以明文打开？';

  @override
  String get viewerShareAsPlaintextTitle => '以明文分享？';

  @override
  String viewerPlaintextDialogBody(String name) {
    return '“$name”将被解密为 orbit-tmp 中的临时明文副本，以便其他应用使用。';
  }

  @override
  String get documentDecreaseTextSize => '减小文字';

  @override
  String get documentIncreaseTextSize => '增大文字';

  @override
  String get documentResetTextSize => '重置文字大小';

  @override
  String get documentFindInDocument => '在文档中查找';

  @override
  String get documentCloseFind => '关闭查找';

  @override
  String get pdfOnlyWebEmailLinks => '只能打开网页和电子邮件链接。';

  @override
  String get pdfOpenExternalLinkTitle => '打开外部链接？';

  @override
  String get pdfOpenLinkFailed => '无法打开链接。';

  @override
  String get pdfOutline => '目录';

  @override
  String get pdfCloseOutline => '关闭目录';

  @override
  String get pdfUntitled => '无标题';

  @override
  String get pdfSearchPrompt => '输入以搜索此文档';

  @override
  String get pdfSearching => '正在搜索...';

  @override
  String pdfSearchingFound(int count) {
    return '正在搜索... 已找到 $count 个';
  }

  @override
  String get pdfOpening => '正在打开 PDF';

  @override
  String get pdfOpenFailedTitle => '无法打开此 PDF。';

  @override
  String get pdfPasswordNeededBody => '打开此 PDF 需要密码。文件仍安全地保存在您的保险库中。';

  @override
  String get pdfSearchHint => '在文档中搜索';

  @override
  String get pdfCloseSearch => '关闭搜索';

  @override
  String get pdfPreviousPage => '上一页';

  @override
  String get pdfNextPage => '下一页';

  @override
  String get pdfGoToPage => '转到页面';

  @override
  String pdfPageIndicator(int page, int pages) {
    return '第 $page 页，共 $pages 页';
  }

  @override
  String get pdfDayMode => '日间模式';

  @override
  String get pdfNightMode => '夜间模式';

  @override
  String get pdfPasswordRequired => '需要密码';

  @override
  String get pdfPasswordWrong => '密码不正确。请重试。';

  @override
  String get pdfPasswordProtected => '此 PDF 受密码保护。';

  @override
  String get pdfShowPassword => '显示密码';

  @override
  String get pdfHidePassword => '隐藏密码';

  @override
  String pdfPageRangeError(int count) {
    return '请输入 1 到 $count 之间的页码。';
  }

  @override
  String get pdfPageNumberLabel => '页码';

  @override
  String get mediaNoFurtherDetails => '没有更多详细信息。';

  @override
  String get mediaPlaybackFailed => '播放失败。';

  @override
  String get mediaBackgroundStopped => '后台播放已停止';

  @override
  String get mediaPlayingInBackground => '正在后台播放';

  @override
  String get mediaBackgroundUnavailable => '无法后台播放';

  @override
  String get mediaTracksTitle => '音频和字幕';

  @override
  String get mediaSubtitles => '字幕';

  @override
  String get mediaTracksOff => '关闭';

  @override
  String get mediaNoEmbeddedTracks => '没有内嵌轨道。';

  @override
  String get mediaPlaybackDetails => '播放详情';

  @override
  String get mediaOpening => '正在打开媒体';

  @override
  String mediaCannotPlay(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '此$_temp0无法播放此文件。';
  }

  @override
  String get mediaUnlockControls => '解锁控件';

  @override
  String get mediaLockControls => '锁定控件';

  @override
  String get mediaBack10Seconds => '后退 10 秒';

  @override
  String get mediaForward10Seconds => '前进 10 秒';

  @override
  String get mediaMute => '静音';

  @override
  String get mediaUnmute => '取消静音';

  @override
  String get mediaPictureInPicture => '画中画';

  @override
  String get mediaExitFullscreen => '退出全屏';

  @override
  String get mediaFullscreen => '全屏';

  @override
  String get mediaReplay => '重播';

  @override
  String get mediaPlay => '播放';

  @override
  String get mediaStopBackground => '停止后台播放';

  @override
  String get mediaPlayInBackground => '后台播放';

  @override
  String get mediaPlaybackSpeed => '播放速度';

  @override
  String get mediaFitContain => '完整显示';

  @override
  String get mediaFitCover => '裁剪填满';

  @override
  String get mediaFitFill => '拉伸填充';

  @override
  String mediaFitHint(String fit) {
    return '画面：$fit';
  }

  @override
  String mediaVideoFitTooltip(String fit) {
    return '视频画面：$fit';
  }

  @override
  String mediaVolumeHint(int percent) {
    return '音量 $percent%';
  }

  @override
  String mediaBrightnessHint(int percent) {
    return '亮度 $percent%';
  }

  @override
  String get mediaOrientationTooltip => '屏幕方向';

  @override
  String get mediaOrientationAuto => '自动旋转';

  @override
  String get mediaOrientationPortrait => '竖屏';

  @override
  String get mediaOrientationLandscape => '横屏';

  @override
  String mediaOrientationHint(String mode) {
    return '方向：$mode';
  }

  @override
  String get lockUnlockTitle => '解锁 Orbit';

  @override
  String get lockSubtitle => 'Orbit 已锁定';

  @override
  String get lockDescription => '验证屏幕锁定以打开您的保险库。';

  @override
  String get lockScreenBody => '验证屏幕锁定以访问您的保险库。';

  @override
  String get lockAuthCanceled => '身份验证已取消。请重试。';

  @override
  String get settingsAppLockSaveFailed => '无法保存应用锁设置。';

  @override
  String settingsAppLockNoScreenLock(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '请先在$_temp0上设置屏幕锁定。';
  }

  @override
  String get settingsAppLockEnableTitle => '启用应用锁';

  @override
  String get settingsAppLockConfirmSubtitle => '确认屏幕锁定';

  @override
  String get settingsAppLockConfirmDescription => '打开 Orbit 时将需要屏幕锁定验证。';

  @override
  String get settingsAppLockVerifyFailed => '无法验证屏幕锁定。';

  @override
  String get settingsAppLockTitle => '应用锁';

  @override
  String get settingsAppLockSubtitle => '打开 Orbit 时需要屏幕锁定验证';

  @override
  String get settingsBlockScreenshotsTitle => '阻止截屏';

  @override
  String get settingsBlockScreenshotsSubtitle => '在截屏和最近使用的应用中隐藏 Orbit';

  @override
  String get settingsLockAfter => '锁定时间';

  @override
  String get settingsLockImmediately => '立即';

  @override
  String get settingsLockOneMinute => '1 分钟';

  @override
  String get settingsLockFiveMinutes => '5 分钟';

  @override
  String get settingsDataPrivacySection => '数据与隐私';

  @override
  String get settingsColorSchemeLabel => '配色方案';

  @override
  String get settingsAccentLabel => '强调色';

  @override
  String get settingsAccentOrbitBlue => 'Orbit 蓝';

  @override
  String get settingsAccentDynamic => '动态';

  @override
  String get settingsOpenSourceSection => '开源与法律';

  @override
  String get settingsSecurityLockOn => '开';

  @override
  String get settingsSecurityLockOff => '关';

  @override
  String get settingsBackupStatusConnected => 'Telegram';

  @override
  String get settingsBackupStatusWifi => 'Wi-Fi';

  @override
  String get settingsBackupStatusLocal => '本地';

  @override
  String settingsOcrShortSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '在此$_temp0上识别照片和 PDF 中的文字。任何内容都不会离开您的设备。';
  }

  @override
  String settingsVersionLabel(String version) {
    return '版本 $version';
  }

  @override
  String get librarySortTooltip => '排序';

  @override
  String get librarySortDate => '日期';

  @override
  String get librarySortAscending => '升序';

  @override
  String get librarySortDescending => '降序';

  @override
  String get librarySortFoldersFirst => '文件夹在前';

  @override
  String get libraryFilterTooltip => '按类型筛选';

  @override
  String get libraryDragToMoveHint => '拖到文件夹即可移动';

  @override
  String get shareFoldersUnsupported => '无法分享文件夹。';

  @override
  String get shareLimitExceeded => '一次最多可分享 50 个文件。';

  @override
  String get shareOrbitFilesTitle => '分享 Orbit 文件';

  @override
  String get sharePrepareFailed => '无法准备要分享的文件。';

  @override
  String trashDeletedOn(String date) {
    return '删除于 $date';
  }

  @override
  String get homeFoldersTitle => '文件夹';

  @override
  String get welcomeSlide2Title => '您的云端。没有中间人。';

  @override
  String welcomeSlide2Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '文件存放在您自己的 Telegram 私人频道中，离开$_temp0前就已加密。';
  }

  @override
  String get welcomeSlide3Title => '只有您持有密钥';

  @override
  String welcomeSlide3Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': '设备',
        'pc': '设备',
        'other': '手机',
      },
    );
    return '保存一次您的 24 个单词，即可在任何$_temp0上打开保险库。其他人都无法重置。';
  }

  @override
  String welcomeSlideIndicator(int current, int total) {
    return '第 $current 页，共 $total 页';
  }

  @override
  String transfersSummaryLive(int active, int total) {
    return '$active/$total 进行中';
  }

  @override
  String transfersSummaryQueued(int count) {
    return '$count 个排队中';
  }

  @override
  String transfersSummaryIssue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个问题',
    );
    return '$_temp0';
  }

  @override
  String transfersSummaryDone(int count) {
    return '$count 个已完成';
  }

  @override
  String transfersRateLimitCooldown(int seconds) {
    return 'Telegram 要求 Orbit 暂停 · $seconds 秒后继续';
  }

  @override
  String get transfersRateLimitHardPaused => '由于长时间或多次触发速率限制，Telegram 同步已自动暂停以保护您的账号。请等待几分钟后再继续。';

  @override
  String get transfersRateLimitResume => '继续';

  @override
  String get telegramCredentialsGuidedSubtitle => '一次性设置（约 60 秒）。创建您自己的免费 Telegram API 密钥，让保险库只在您的账号下运行。';

  @override
  String get telegramGuideStep1Title => '打开 Telegram 的开发者页面';

  @override
  String get telegramGuideStep1Body => '使用手机号登录，然后点按 API development tools。';

  @override
  String get telegramGuideStep2Title => '创建免费的应用密钥';

  @override
  String get telegramGuideStep2Body => '输入任意 App title 和 Short name（如 OrbitVault），选择 Android，将 URL 留空，然后点按 Create application。';

  @override
  String get telegramGuideStep3Title => '复制并返回 Orbit';

  @override
  String get telegramGuideStep3Body => '复制您的 App api_id 和 App api_hash（可两行一起复制），然后返回 — Orbit 会自动填入。';

  @override
  String get telegramPasteFromClipboard => '从剪贴板粘贴';

  @override
  String get telegramClipboardNothingFound => '剪贴板中未找到 API ID 或 32 位 API hash。请从 my.telegram.org 复制后重试。';

  @override
  String get telegramApiHashInvalidLength => 'API hash 应为 32 个字母和数字。';

  @override
  String get telegramRiskNotice => '使用自己的密钥可让您的账号与共享流量隔离。Telegram 并非官方存储后端，因此建议使用备用账号，并另外保留一份备份。';

  @override
  String get settingsTelegramByoTitle => '使用您自己的 Telegram API 密钥';

  @override
  String get settingsTelegramByoBody => '共享密钥会汇集所有 Orbit 用户的流量，增加触发速率限制和被封禁的风险，一旦被限流或撤销还可能导致同步停止。使用您在 my.telegram.org 免费获取的密钥，可隔离您的账号并由您掌控同步。您的文件和 Orbit Vault 频道绝不会被删除 — 您只需确认一次手机验证码。';

  @override
  String get settingsTelegramByoAction => '切换到我自己的密钥';

  @override
  String get settingsTelegramByoConfirmTitle => '切换到您自己的 API 密钥？';

  @override
  String get settingsTelegramByoConfirmBody => '个人密钥比共享密钥更安全，因为您的流量绝不会与其他 Orbit 用户混在一起。您的文件和 Orbit Vault 频道会完整保留 — 您只需确认一次手机验证码。';

  @override
  String get settingsTelegramByoConfirmAction => '继续';

  @override
  String get settingsTelegramPersonalKeyTitle => '个人 Telegram API 密钥';

  @override
  String settingsTelegramPersonalKeySubtitle(String lastFour) {
    return '正在使用您自己的密钥 · API ID ···$lastFour';
  }

  @override
  String get settingsTelegramChangeKeyAction => '更换密钥';

  @override
  String get settingsTelegramSwitchFailed => '无法切换您的 Telegram API 密钥。现有的保险库和文件没有变化。请重试。';

  @override
  String get errorGeneric => '出了点问题。请重试。';

  @override
  String get errorEnterName => '请输入名称。';

  @override
  String get errorFolderInsideItself => '文件夹不能放入自身。';

  @override
  String get errorChooseLiveFolder => '请选择一个使用中的文件夹作为目标。';

  @override
  String get errorExportInsideApp => '请选择 Orbit 应用数据之外的导出文件夹。';

  @override
  String get errorOnlyTrashPurged => '只能彻底删除回收站中的项目。';

  @override
  String get errorStagedFileMissing => '待上传的文件已丢失。';

  @override
  String get errorDestinationGone => '该目标文件夹已不存在。';

  @override
  String get errorFileChanged => '该文件在添加过程中发生了更改。';

  @override
  String get errorFileGone => '该文件已不存在。';

  @override
  String get errorItemGone => '该项目已不存在。';

  @override
  String get errorNoStoredContent => '此文件没有已存储的内容。';

  @override
  String get errorTypeNotPlayable => '无法播放此类型的文件。';

  @override
  String errorFileOverLimit(String limit) {
    return '该文件超过 $limit 的限制。';
  }

  @override
  String errorFilesOverLimit(String limit) {
    return '这些文件超过 $limit 的限制。';
  }

  @override
  String errorTooManyParts(String limit) {
    return '该文件需要超过 $limit 个分块。';
  }

  @override
  String errorZipTooLarge(String limit) {
    return '压缩包大于 $limit。';
  }

  @override
  String errorZipExpandsTooLarge(String limit) {
    return '压缩包解压后超过 $limit。';
  }

  @override
  String errorZipEntryTooLarge(String limit) {
    return '条目大于 $limit。';
  }

  @override
  String errorZipTooManyEntries(String limit) {
    return '压缩包包含超过 $limit 个条目。';
  }

  @override
  String get errorZipInvalid => '这不是有效的 ZIP 压缩包。';

  @override
  String get errorZipEncrypted => '不支持加密的 ZIP 压缩包。';

  @override
  String get errorZipSymlink => '不支持符号链接条目。';

  @override
  String errorZipUnsafePath(String path) {
    return '已跳过不安全的路径：$path';
  }

  @override
  String get errorCompressNothing => '请至少选择一个要压缩的项目。';

  @override
  String get errorCompressItemGone => '所选的某个项目已不存在。';

  @override
  String errorCompressTooLarge(String limit) {
    return '所选文件大于 $limit。';
  }

  @override
  String get bootstrapFailureVaultFolderReconnect => '找不到保险库文件夹。请重新连接或恢复该文件夹，然后重试。';

  @override
  String get updateErrorDownload => '无法下载更新。';

  @override
  String get updateErrorFileGone => '已下载的更新不再可用。';

  @override
  String get updateErrorInstaller => '无法启动安装程序。';

  @override
  String get updateErrorVerify => '无法验证更新。';

  @override
  String get transferFailed => '传输失败。';

  @override
  String transferFloodWait(int seconds) {
    return 'Telegram 要求等待 $seconds 秒。';
  }

  @override
  String get transferNotificationTitle => 'Orbit 正在传输';

  @override
  String transferNotificationProgress(int percent) {
    return '已完成 $percent%';
  }

  @override
  String get transferNotificationChannel => '导入进行时显示。';

  @override
  String durationSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String durationMinutes(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours 小时 $minutes 分';
  }

  @override
  String dateDayMonth(String weekday, int day, String month) {
    return '$month$day日 $weekday';
  }

  @override
  String dateDayMonthYear(int day, String month, int year) {
    return '$year年$month$day日';
  }

  @override
  String dateMonthYear(String month, int year) {
    return '$year年$month';
  }

  @override
  String mediaTrackNumber(int number) {
    return '轨道 $number';
  }

  @override
  String get previewPasswordTitle => '此文档受密码保护';

  @override
  String get previewPasswordBody => '移除密码后即可预览。';

  @override
  String previewDetected(String format) {
    return '根据文件内容识别为 $format。';
  }

  @override
  String get previewFileEmpty => '此文件为空。';

  @override
  String get previewSvgSource => '正在显示 SVG 源代码。';

  @override
  String previewFirstOf(String shown, String total) {
    return '显示前 $shown，共 $total。';
  }

  @override
  String previewTruncated(int count) {
    return '预览在 $count 个字符处截断。';
  }

  @override
  String get previewUnavailable => '此格式无法预览';

  @override
  String previewHexFirst(int count) {
    return '以十六进制显示前 $count 个字节。';
  }

  @override
  String get previewHexHeader => '文件头的十六进制预览。';

  @override
  String get previewFileTooLarge => '此文件过大，无法预览。';

  @override
  String get previewDocumentTooLarge => '此文档过大，无法预览。';

  @override
  String get previewTooManyParts => '此文件的组成部分过多，无法预览。';

  @override
  String get previewDamaged => '无法读取此文档。它可能已损坏。';

  @override
  String get previewReadDocumentFailed => '无法读取此文档。';

  @override
  String get previewReadWordFailed => '无法读取此 Word 文档。';

  @override
  String get previewReadSpreadsheetFailed => '无法读取此电子表格。';

  @override
  String get previewReadPresentationFailed => '无法读取此演示文稿。';

  @override
  String get previewReadBookFailed => '无法读取此书。';

  @override
  String get previewNoText => '未找到可读文字。';

  @override
  String get previewNoTextLegacy => '在此旧格式文件中未找到可读文字。';

  @override
  String get previewNoTextPresentation => '在此演示文稿中未找到可读文字。';

  @override
  String get previewLegacyPartial => '旧格式只能部分预览。';

  @override
  String get previewLegacyParsed => '旧格式。正在显示提取的文字。格式和媒体可能缺失。';

  @override
  String get previewLegacyRecovered => '旧格式。正在显示恢复的文字。格式和部分内容可能缺失。';

  @override
  String previewSlidesLimit(int count) {
    return '仅提取了前 $count 张幻灯片。';
  }

  @override
  String previewSectionsLimit(int count) {
    return '仅提取了前 $count 个章节。';
  }

  @override
  String get previewCellsOmitted => '部分工作表、行或单元格已省略。';

  @override
  String get previewContentOmitted => '部分内容已省略。';

  @override
  String get previewBinaryWorkbook => '从二进制工作簿提取的文字。部分内容可能缺失。';

  @override
  String previewSheetName(int number) {
    return '工作表 $number';
  }

  @override
  String localVaultCreate(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '在此$_temp0上创建保险库';
  }

  @override
  String get localVaultBody => '您的文件会加密并保存在您选择的文件夹中。';

  @override
  String get syncTitle => '与 Telegram 同步';

  @override
  String syncSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '在您自己的 Telegram 私人频道中保留文件和文件夹的加密副本。您的文件仍保存在此$_temp0上。';
  }

  @override
  String syncOffNote(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '关闭同步时，唯一的副本在此$_temp0上。您可以稍后在“设置”中开启。';
  }

  @override
  String get syncStatusOff => '关闭';

  @override
  String get syncStatusNotConnected => '未连接 Telegram';

  @override
  String get syncStatusPaused => '已暂停';

  @override
  String get syncStatusSyncing => '正在同步';

  @override
  String get syncStatusWaiting => '等待中';

  @override
  String get syncStatusAttention => '需要处理';

  @override
  String get syncStatusUpToDate => '已是最新';

  @override
  String syncLast(String when) {
    return '上次同步：$when';
  }

  @override
  String syncFirstWarning(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '首次同步完成之前，丢失此$_temp0就意味着丢失您的文件。仅凭恢复短语无法找回它们。';
  }

  @override
  String get syncWaitingBody => 'Orbit 会自动重试。';

  @override
  String get syncNotConnectedBody => '登录之前不会上传任何内容。';

  @override
  String get syncProblemConnection => 'Orbit 无法连接到您的 Telegram 账户。请检查网络连接，或重新登录。';

  @override
  String syncProblemElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '此保险库在其他设备上被更改。同步已停止，以免丢失这些更改。您在此$_temp0上的文件是安全的。';
  }

  @override
  String syncProblemUpload(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '上传持续失败。您在此$_temp0上的文件是安全的，Orbit 会继续尝试。';
  }

  @override
  String get syncConnect => '连接';

  @override
  String get syncPause => '暂停';

  @override
  String get syncResume => '继续';

  @override
  String get syncOnConfirmTitle => '要将此保险库与 Telegram 同步吗？';

  @override
  String get syncOffTitle => '要关闭同步吗？';

  @override
  String syncOffBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '您的文件仍保存在此$_temp0上。Telegram 上的副本也会保留，但不再更新。';
  }

  @override
  String get syncOffKeep => '保留副本';

  @override
  String get syncOffDelete => '删除副本';

  @override
  String get syncDeleteTitle => '要删除 Telegram 上的副本吗？';

  @override
  String syncDeleteBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '这会从 Telegram 永久删除加密副本。唯一剩下的副本在此$_temp0上。';
  }

  @override
  String get syncDeleted => '已删除 Telegram 上的副本。';

  @override
  String get syncDeleteFailed => '同步已关闭，但无法删除 Telegram 上的副本。请检查网络连接，然后重试。';

  @override
  String get syncDeleteCopy => '删除 Telegram 上的副本';

  @override
  String keepLocalTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '将文件保存在此$_temp0上';
  }

  @override
  String keepLocalSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '下载所有内容，使主副本位于此$_temp0上。之后您可以开启或关闭同步。';
  }

  @override
  String keepLocalConfirmTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '要将文件保存在此$_temp0上吗？';
  }

  @override
  String keepLocalConfirmBody(String device, String size) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return 'Orbit 会将 $size 的加密文件下载到您的保险库文件夹并进行检查。恢复短语和 Telegram 副本会保留，同步将默认开启。\n\n此后，请只在此$_temp0上更改保险库。其他设备上的更改不会同步到这里，并会使同步停止。';
  }

  @override
  String get keepLocalAction => '下载';

  @override
  String get keepLocalProgressTitle => '正在下载您的保险库';

  @override
  String get keepLocalProgressBody => '请保持 Orbit 打开。如果停止，保险库会保持原样，您可以稍后继续。完成后 Orbit 会重新加载。';

  @override
  String get keepLocalPreparing => '正在检查您的保险库…';

  @override
  String get keepLocalStop => '停止';

  @override
  String get keepLocalStopped => '下载已停止。您的保险库没有变化。';

  @override
  String get keepLocalUnfinished => '请先完成或取消“传输”中的上传，然后重试。';

  @override
  String keepLocalElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return 'Telegram 上的文件列表与此$_temp0不一致，可能是其他设备更改了保险库。未做任何更改。';
  }

  @override
  String get keepLocalFailed => '无法完成下载。您的保险库没有变化。请检查网络连接和可用空间，然后重试以继续。';

  @override
  String get macHome => '主页';

  @override
  String get macForward => '前进';

  @override
  String get macShowSidebar => '显示边栏';

  @override
  String get macHideSidebar => '隐藏边栏';

  @override
  String get macAdd => '添加';

  @override
  String get macMenuFile => '文件';

  @override
  String get macMenuEdit => '编辑';

  @override
  String get macMenuView => '显示';

  @override
  String get macMenuGo => '前往';

  @override
  String get macMenuWindow => '窗口';

  @override
  String get macMoveTo => '移动到…';

  @override
  String get macCopyTo => '复制到…';

  @override
  String get macMoveToTrash => '移到回收站';

  @override
  String get macDeselectAll => '取消全选';

  @override
  String get macToggleSidebar => '显示或隐藏边栏';

  @override
  String get macEnclosingFolder => '上层文件夹';

  @override
  String get macRedo => '重做';

  @override
  String get macCut => '剪切';

  @override
  String get macPaste => '粘贴';

  @override
  String get macMenuHelp => '帮助';

  @override
  String get macShortcutsTitle => '键盘快捷键';

  @override
  String get macHelpSelecting => '选择';

  @override
  String get macHelpFiles => '文件和文件夹';

  @override
  String get macHelpWindow => '窗口';

  @override
  String get macHelpSelectOne => '选择一项';

  @override
  String get macHelpSelectRange => '选择连续多项';

  @override
  String get macHelpSelectMore => '添加或移除一项';

  @override
  String get macHelpSelectBox => '框选';

  @override
  String get macHelpMoveSelection => '移动所选项';

  @override
  String get macHelpExtendSelection => '扩展选择范围';

  @override
  String get macHelpMoreActions => '更多操作';

  @override
  String get macHelpClick => '点按';

  @override
  String get macHelpDoubleClick => '连按两下';

  @override
  String get macHelpShiftClick => '按住 Shift 点按';

  @override
  String get macHelpCommandClick => '按住 Command 点按';

  @override
  String get macHelpRightClick => '右键点按';

  @override
  String get macHelpDrag => '从空白处拖动';

  @override
  String get macFilterFolders => '筛选文件夹';

  @override
  String macAddingFiles(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
    );
    return '正在添加 $_temp0 · $percent%';
  }

  @override
  String get detailsBackup => '备份';

  @override
  String get backupOnTelegram => '已在 Telegram';

  @override
  String get backupWaiting => '等待上传';

  @override
  String backupLocalOnly(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac',
        'pc': '电脑',
        'other': '手机',
      },
    );
    return '仅在这台$_temp0上';
  }

  @override
  String get macCompressing => '正在压缩…';

  @override
  String get macDeletingRemote => '正在从 Telegram 删除…';

  @override
  String get macDeleteWaiting => '等待从 Telegram 删除';

  @override
  String get macDeleteKept => '已删除的文件仍保留在 Telegram 上，因为另一台设备更改了此保险库';

  @override
  String get trashDeleteRemoteNote => 'Telegram 上的加密副本也会被删除，恢复短语无法将其找回。';

  @override
  String get macSyncOff => '同步已关闭';

  @override
  String macSyncProgress(int done, int total) {
    return '正在同步 $done/$total';
  }

  @override
  String macUndoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': '撤销移动',
        'copy': '撤销复制',
        'rename': '撤销重命名',
        'trash': '撤销移到回收站',
        'newFolder': '撤销新建文件夹',
        'other': '撤销',
      },
    );
    return '$_temp0';
  }

  @override
  String macRedoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': '重做移动',
        'copy': '重做复制',
        'rename': '重做重命名',
        'trash': '重做移到回收站',
        'newFolder': '重做新建文件夹',
        'other': '重做',
      },
    );
    return '$_temp0';
  }

  @override
  String get macUndone => '已撤销。';

  @override
  String get macRedone => '已重做。';

  @override
  String get macUndoFailed => '操作失败，未做任何更改。';

  @override
  String get macDuplicate => '制作副本';

  @override
  String macDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已为 $count 个项目制作副本。',
    );
    return '$_temp0';
  }

  @override
  String get macMoveHere => '移动到此处';

  @override
  String get macNothingToPaste => '请先在 Orbit 或访达中复制文件，然后粘贴。';

  @override
  String get macHelpDragMove => '拖到文件夹上';

  @override
  String get macHelpDragCopy => 'Option + 拖动';

  @override
  String get errorPlacesChanged => '这些项目之后发生了变化，因此未做任何更改。';

  @override
  String get errorFolderNotEmpty => '此文件夹中现在有项目，因此已保留。';

  @override
  String clashTitle(String name) {
    return '“$name”已存在';
  }

  @override
  String clashBody(String folder) {
    return '$folder 中已有同名项目。';
  }

  @override
  String get clashReplaceNote => '替换会将现有项目移到回收站。';

  @override
  String get clashMergeNote => '合并会将所有内容放入一个文件夹，同名文件都会保留。';

  @override
  String get clashKeepBoth => '保留两者';

  @override
  String get clashReplace => '替换';

  @override
  String get clashMerge => '合并';

  @override
  String get clashSkip => '跳过';

  @override
  String clashApplyAll(int count) {
    return '应用到全部（剩余 $count 个）';
  }

  @override
  String get errorNameTaken => '此文件夹中已使用该名称。';

  @override
  String get renameExtensionTitle => '更改扩展名？';

  @override
  String renameExtensionBody(String name) {
    return '文件将命名为“$name”，可能无法再打开。';
  }

  @override
  String get renameExtensionKeep => '保留扩展名';

  @override
  String get renameExtensionChange => '更改';

  @override
  String macRenameTitle(int count) {
    return '重命名 $count 个项目';
  }

  @override
  String get macRenameReplaceMode => '替换文本';

  @override
  String get macRenameAddMode => '添加文本';

  @override
  String get macRenameNumberMode => '编号';

  @override
  String get macRenameFind => '查找';

  @override
  String get macRenameWith => '替换为';

  @override
  String get macRenameBefore => '名称之前';

  @override
  String get macRenameAfter => '名称之后';

  @override
  String get macRenameBase => '名称';

  @override
  String get macRenameProblem => '有些名称为空或已被使用。';

  @override
  String get trashSearchHint => '搜索回收站';

  @override
  String get trashFolderEmpty => '此文件夹为空。';

  @override
  String trashTotalSize(String size) {
    return '总大小：$size。';
  }

  @override
  String get trashRestoreAskTitle => '要恢复到哪里？';

  @override
  String get trashRestoreInTrash => '原文件夹也在回收站中。';

  @override
  String get trashRestoreGone => '原文件夹已不存在。';

  @override
  String get trashRestoreFolderToo => '同时恢复文件夹';

  @override
  String get trashRestoreChoose => '选择文件夹…';

  @override
  String get trashRestoreTo => '恢复到';

  @override
  String get trashDateDeleted => '删除日期';

  @override
  String get macImportPreparing => '正在准备导入…';

  @override
  String macImportProgress(int done, int total) {
    return '正在导入 $done/$total';
  }

  @override
  String macImportPaused(int done, int total) {
    return '导入已暂停 · $done/$total';
  }

  @override
  String get macImportCancel => '取消导入';

  @override
  String get macImportTitle => '导入这些文件？';

  @override
  String macImportTooLarge(int count) {
    return '超过 4 GB 限制，将不导入：$count';
  }

  @override
  String macImportDuplicates(int count) {
    return '跳过保险库中已有的文件（$count）';
  }

  @override
  String macImportNoSpace(String needed, String free) {
    return '可用空间不足。需要 $needed，仅剩 $free。';
  }

  @override
  String get macImportNothing => '这里没有可导入的内容。';

  @override
  String macImportDone(int count) {
    return '已添加文件：$count';
  }

  @override
  String macImportStopped(int count) {
    return '导入已停止。已添加文件：$count';
  }

  @override
  String get macImportFailedTitle => '有些文件未导入';

  @override
  String get macImportLink => '不导入链接。';

  @override
  String get macImportChoose => '选择要导入的文件或文件夹。原件保持不动。';

  @override
  String get errorDiskFull => '可用空间不足。';

  @override
  String get macExport => '导出';

  @override
  String get macExportMessage => '选择保存位置。导出的文件未加密。';

  @override
  String macExporting(int done, int total) {
    return '正在导出 $done/$total';
  }

  @override
  String macExportDone(int count) {
    return '已导出文件：$count';
  }

  @override
  String macExportStopped(int count) {
    return '导出已停止。已导出文件：$count';
  }

  @override
  String get macExportFailedTitle => '有些文件未导出';

  @override
  String get clashOverwriteNote => '替换会覆盖现有文件，且无法撤销。';

  @override
  String get transfersClearCompleted => '清除已完成的传输';

  @override
  String get transfersClearFailed => '无法清除列表。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant(): super('zh_Hant');

  @override
  String get actionRetry => '重試';

  @override
  String get actionCancel => '取消';

  @override
  String get actionBack => '返回';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionRestore => '還原';

  @override
  String get actionView => '檢視';

  @override
  String get actionUndo => '復原';

  @override
  String get actionCreate => '建立';

  @override
  String get actionRename => '重新命名';

  @override
  String get actionDetails => '詳細資訊';

  @override
  String get actionUpdate => '更新';

  @override
  String get actionTryAgain => '再試一次';

  @override
  String get actionOk => '確定';

  @override
  String get actionStartOver => '重新開始';

  @override
  String get actionClose => '關閉';

  @override
  String get commonFolder => '資料夾';

  @override
  String get commonFile => '檔案';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個資料夾',
    );
    return '$_temp0';
  }

  @override
  String get bootstrapOpeningSemantics => '正在開啟您的保險庫';

  @override
  String get bootstrapUnlocking => '正在解鎖您的保險庫';

  @override
  String get storageOpenFailureTitle => 'Orbit 無法開啟應用程式儲存空間';

  @override
  String get storageOpenFailureBody => '請釋出一些空間或重新啟動應用程式，然後再試一次。';

  @override
  String get shareAddFailed => '無法加入該檔案。';

  @override
  String get addedToTransfers => '已加入傳輸';

  @override
  String get bootstrapFailureTitle => 'Orbit 無法開啟您的保險庫';

  @override
  String get bootstrapRetrySemantics => '重試開啟保險庫';

  @override
  String get bootstrapStartOverSemantics => '重新開始並移除本機存取權';

  @override
  String get bootstrapStartOverRemoveSemantics => '移除本機存取權並重新開始';

  @override
  String get startOverTitle => '要重新開始嗎？';

  @override
  String get startOverDetailNoSession => '這會移除此裝置上儲存的金鑰和 Telegram 工作階段資料。保險庫檔案會保留，直到您以短語還原或清除應用程式儲存空間。';

  @override
  String get startOverDetailWithSession => '這會刪除此裝置上該保險庫的本機資料、已儲存的金鑰和 Telegram 工作階段資料。您之後可以用復原短語還原。';

  @override
  String get bootstrapFailureKeyRead => '無法讀取已儲存的保險庫金鑰。';

  @override
  String get bootstrapFailureVaultRead => '無法讀取保險庫檔案。請再試一次。';

  @override
  String get bootstrapFailureTelegramNotReady => 'Telegram 尚未就緒。請再試一次。';

  @override
  String get bootstrapFailureGeneric => '開啟保險庫時發生錯誤。';

  @override
  String get bootstrapFailureVaultFolderMissing => '找不到本機保險庫資料夾。';

  @override
  String get bootstrapFailureResetFailed => '無法重設本機保險庫。';

  @override
  String get bootstrapFailureVaultNotFoundTelegram => '在您的 Telegram 頻道中找不到此短語對應的備份。請檢查短語和 Telegram 帳號，然後點一下「重試」。「重新開始」會建立新的保險庫。';

  @override
  String get bootstrapFailureVaultNotFoundLocal => '在此裝置上找不到此短語對應的保險庫資料。如果該保險庫已備份到 Telegram，請選擇「重新開始」，先連接 Telegram，再進行還原。';

  @override
  String get tabLibrary => '檔案庫';

  @override
  String get tabRecent => '最近';

  @override
  String get tabSettings => '設定';

  @override
  String updateBannerTitle(String version) {
    return 'Orbit $version 已可更新';
  }

  @override
  String get updateBannerDismissTooltip => '關閉更新通知';

  @override
  String get transfersPillHint => '開啟傳輸';

  @override
  String transfersPillLabel(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
    );
    return '正在上傳 $_temp0 · $percent%';
  }

  @override
  String get settingsAppearanceSection => '外觀';

  @override
  String get themeSystem => '系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String themeFollowingPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '目前跟隨此$_temp0。選擇淺色或深色即可變更。';
  }

  @override
  String get themeDarkOn => 'Orbit 正在使用深色。';

  @override
  String get themeLightOn => 'Orbit 正在使用淺色。';

  @override
  String get themeSaveFailed => '無法儲存外觀。';

  @override
  String get settingsDynamicColorTitle => '動態色彩';

  @override
  String get settingsDynamicColorSubtitle => '在 Android 12 以上版本配合桌布顏色。';

  @override
  String get settingsDynamicColorSemantics => '來自桌布的動態色彩';

  @override
  String get settingsLanguageSection => '語言';

  @override
  String get languageSystem => '系統';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageChineseSimplified => '简体中文';

  @override
  String get languageChineseTraditional => '繁體中文';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageSaveFailed => '無法儲存語言。';

  @override
  String get settingsSecuritySection => '安全性';

  @override
  String get recoveryPhraseTitle => '復原短語';

  @override
  String get settingsRecoveryPhraseSubtitle => '顯示或複製用來還原此保險庫的 24 個單字。';

  @override
  String get settingsLocalIndexTitle => '本機索引';

  @override
  String settingsLocalIndexSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '名稱、大小和資料夾儲存在此$_temp0上加密的 SQLCipher 資料庫中。檔案內容始終保持密封。';
  }

  @override
  String get settingsBackupSection => '備份';

  @override
  String get settingsBackupWifiTitle => '僅限 Wi-Fi';

  @override
  String get settingsBackupWifiSubtitle => '僅在連上 Wi-Fi 時上傳。';

  @override
  String get settingsBackupWifiSemantics => '僅透過 Wi-Fi 上傳';

  @override
  String get settingsBackupChargingTitle => '僅限充電時';

  @override
  String get settingsBackupChargingSubtitle => '僅在充電時上傳。';

  @override
  String get settingsBackupChargingSemantics => '僅在充電時上傳';

  @override
  String get settingsBackupCameraTitle => '相機資料夾';

  @override
  String get settingsBackupCameraNotSet => '未設定';

  @override
  String get settingsBackupCameraRemove => '移除';

  @override
  String get settingsTelegramBackupTitle => '備份到 Telegram';

  @override
  String get settingsTelegramBackupSubtitle => '將加密檔案儲存在您自己的私人頻道中。復原短語不變。';

  @override
  String get settingsTelegramConnectedTitle => 'Telegram 備份已連接';

  @override
  String get settingsTelegramConnectedSubtitle => '加密檔案儲存在您自己的 Telegram 私人頻道中。';

  @override
  String get settingsTelegramConfirmTitle => '要備份到 Telegram 嗎？';

  @override
  String get settingsTelegramConfirmBody => '您將使用電話號碼登入。Orbit 會建立一個私人頻道，上傳您的加密檔案，並保留相同的復原短語。';

  @override
  String get settingsTelegramConfirmAction => '繼續';

  @override
  String get settingsTelegramProgressTitle => '正在備份到 Telegram';

  @override
  String get settingsTelegramProgressBody => '上傳加密檔案時，請保持應用程式開啟。';

  @override
  String get settingsTelegramProgressPreparing => '正在準備備份...';

  @override
  String settingsTelegramProgressCount(int done, int total) {
    return '$done / $total 個加密分塊';
  }

  @override
  String settingsTelegramMigrateFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '無法備份到 Telegram。您的保險庫仍儲存在此$_temp0上。請檢查網路連線，然後再試一次。';
  }

  @override
  String get settingsDataSection => '資料';

  @override
  String get settingsTrashTitle => '垃圾桶';

  @override
  String get settingsTrashSubtitle => '還原項目或將其永久刪除。';

  @override
  String get transfersTitle => '傳輸';

  @override
  String get settingsTransfersSubtitle => '檢視上傳、暫停或取消上傳，以及查看已完成的檔案。';

  @override
  String get settingsExportTitle => '匯出解密檔案';

  @override
  String get settingsExportSubtitleProgress => '正在將檔案寫入您選擇的資料夾...';

  @override
  String get settingsExportSubtitle => '將每個檔案以明文寫入您選擇的資料夾。';

  @override
  String get settingsVaultSection => '保險庫';

  @override
  String get settingsHealthTitle => '健康狀態';

  @override
  String get settingsHealthSubtitle => '驗證已儲存的分塊仍可解密。';

  @override
  String get settingsAboutSection => '關於';

  @override
  String get settingsUpdatesTitle => '應用程式更新';

  @override
  String get settingsWhereFilesTitle => '檔案儲存位置';

  @override
  String settingsWhereFilesSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '本機保險庫儲存在此$_temp0上。在初始設定時或「設定」中連接 Telegram，即可將加密檔案儲存在您自己的頻道中。';
  }

  @override
  String get settingsDesignGalleryTitle => '設計圖庫';

  @override
  String get settingsDesignGallerySubtitle => '顏色、字型、按鈕、標籤、圖磚和狀態。';

  @override
  String get settingsSourceCodeTitle => '原始碼';

  @override
  String get settingsMitTitle => 'MIT 授權條款';

  @override
  String get settingsMitSubtitle => 'Orbit 以 MIT 授權條款發布。完整條文收錄於原始碼儲存庫。';

  @override
  String get settingsTelegramApiTitle => 'Telegram API';

  @override
  String get settingsTelegramApiSubtitle => 'Telegram 登入使用 Telegram API。Orbit 與 Telegram 沒有關聯，也未獲其認可。';

  @override
  String get settingsSourceCopied => '已複製原始碼連結。';

  @override
  String get folderPickerFailed => '無法開啟資料夾選擇器。';

  @override
  String exportFailedCount(int exported, String path) {
    return '已將 $exported 個檔案匯出到 $path。';
  }

  @override
  String exportFailedPartial(int exported, int failed) {
    return '已匯出 $exported 個檔案。$failed 個檔案無法寫入。';
  }

  @override
  String get exportVaultFailed => '無法匯出保險庫。';

  @override
  String get cameraFolderSaveFailed => '無法儲存相機資料夾。';

  @override
  String get updateStatusCheck => '檢查更新';

  @override
  String get updateStatusChecking => '正在檢查...';

  @override
  String get updateStatusUpToDate => '您使用的是最新版本';

  @override
  String get updateStatusAvailableGeneric => '有可用的更新';

  @override
  String updateStatusAvailableVersion(String version) {
    return '可更新至 $version';
  }

  @override
  String get updateStatusDownloading => '正在下載更新...';

  @override
  String get updateStatusDownloaded => '更新已下載';

  @override
  String get updateStatusAwaitingPermission => '允許安裝應用程式以繼續';

  @override
  String get updateStatusInstalling => '正在開啟安裝程式...';

  @override
  String get updateStatusError => '無法檢查更新。點一下以重試。';

  @override
  String get updateSheetTitle => '更新 Orbit';

  @override
  String get updateWhatsNew => '新功能';

  @override
  String get updateHighlightsFallback => '錯誤修正與效能改善。';

  @override
  String updateVersionOnly(String version) {
    return '版本 $version';
  }

  @override
  String updateVersionFrom(String current, String version) {
    return '版本 $current → $version';
  }

  @override
  String get updateChecking => '正在檢查更新...';

  @override
  String get updateUpToDate => '您使用的是最新版本。';

  @override
  String get updateCheckFailed => '無法檢查更新。';

  @override
  String get updateCheckPrompt => '檢查最新的 Orbit 版本。';

  @override
  String get updateReadyToInstall => '更新已可安裝。';

  @override
  String get updateInstall => '安裝';

  @override
  String get updatePermissionMessage => '請在下一個畫面允許 Orbit 安裝應用程式，然後返回此處。安裝會自動繼續。';

  @override
  String get updatePermissionSettings => '開啟權限設定';

  @override
  String get updateInstalling => '正在開啟系統安裝程式...';

  @override
  String get updateErrorFallback => '無法更新 Orbit。';

  @override
  String updateDownloading(String received) {
    return '正在下載... $received';
  }

  @override
  String updateDownloadProgress(int percent, String received, String total) {
    return '$percent% · $received / $total';
  }

  @override
  String get recoveryNoKey => '此裝置上沒有儲存保險庫金鑰。';

  @override
  String get recoveryReadFailed => '無法讀取保險庫金鑰。請再試一次。';

  @override
  String get recoveryReading => '正在讀取...';

  @override
  String get recoveryConfirmReason => '顯示您的復原短語';

  @override
  String get recoveryNotConfirmed => 'Orbit 無法確認是您本人，因此短語保持隱藏。';

  @override
  String get recoveryShowButton => '顯示復原短語';

  @override
  String recoveryNeedWords(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': '裝置',
        'pc': '裝置',
        'other': '手機',
      },
    );
    return '您需要這些單字才能在其他$_temp0上開啟保險庫。Orbit 無法為您重設。';
  }

  @override
  String get recoveryCopied => '已複製復原短語';

  @override
  String get recoveryCopy => '複製復原短語';

  @override
  String get recoveryHide => '隱藏復原短語';

  @override
  String get recoveryWarning => '任何擁有這 24 個單字的人都能讀取您的保險庫。請妥善保密，切勿分享。';

  @override
  String get onboardingCreateFailed => '無法建立保險庫。請再試一次。';

  @override
  String get vaultLocationMessage => '選擇 Orbit 存放加密保險庫檔案的位置。';

  @override
  String get vaultLocationChoose => '使用此資料夾';

  @override
  String get onboardingPhraseReadFailed => '無法讀取該短語。請再試一次。';

  @override
  String get onboardingSaveKeyFailed => '無法儲存保險庫金鑰。請再試一次。';

  @override
  String get restoreErrorWrongWordCount => '復原短語有 24 個單字。請檢查數量後再試一次。';

  @override
  String get restoreErrorUnknownWord => '其中有單字不在復原單字表中。';

  @override
  String get restoreErrorBadChecksum => '這些單字無法組成有效的復原短語。';

  @override
  String get welcomeTagline => '將檔案私密地儲存在您自己的 Telegram 帳號中。一切始終加密。';

  @override
  String get welcomeNoAccount => '無需 Orbit 帳號。沒有 Orbit 伺服器。';

  @override
  String get welcomeCreateVault => '建立保險庫';

  @override
  String get welcomeCreatingVault => '正在建立保險庫...';

  @override
  String get welcomeRestoreVault => '還原保險庫';

  @override
  String get welcomeTelegramSignIn => '使用 Telegram 登入';

  @override
  String get restoreBackTooltip => '返回歡迎頁面';

  @override
  String get restoreTitle => '還原保險庫';

  @override
  String get restoreSubtitle => '輸入您建立此保險庫時儲存的 24 個單字復原短語。';

  @override
  String get restorePhraseHelper => '24 個單字，以空格分隔。';

  @override
  String get restoringVault => '正在還原保險庫...';

  @override
  String get restoreTelegramConnectedDetail => 'Telegram 帳號已連接。還原即可開啟您的保險庫。';

  @override
  String get restoreTelegramConnectDetail => '儲存在 Telegram 頻道中嗎？請先連接同一帳號，然後輸入短語。';

  @override
  String get restoreTelegramConnected => 'Telegram 已連接';

  @override
  String get restoreTelegramConnect => '連接 Telegram 帳號';

  @override
  String get telegramConfirmTitle => '您已連接';

  @override
  String get telegramCreateVault => '建立新保險庫';

  @override
  String get telegramCreatingVault => '正在建立保險庫...';

  @override
  String get telegramCreateVaultHelper => '從頭開始。';

  @override
  String get telegramRestoreExisting => '還原現有保險庫';

  @override
  String get telegramRestoreExistingHelper => '使用您的 24 個單字復原短語。';

  @override
  String get telegramFilledFromClipboard => '已從剪貼簿填入。';

  @override
  String get telegramBrowserFailed => '無法開啟瀏覽器。請造訪 my.telegram.org/apps';

  @override
  String get telegramCouldNotContinue => '無法連線到 Telegram。請再試一次。';

  @override
  String get telegramEnterApiId => '請輸入有效的 API ID。';

  @override
  String get telegramEnterApiHash => '請輸入您的 API hash。';

  @override
  String get telegramMissingCredentials => '無法開始登入。請再試一次。';

  @override
  String get telegramSaveCredentialsFailed => '無法儲存您的 Telegram 登入資訊。請再試一次。';

  @override
  String get telegramEnterPhone => '請輸入您的電話號碼。';

  @override
  String get telegramEnterCode => '請輸入 Telegram 傳送的驗證碼。';

  @override
  String get telegramCodeResent => '驗證碼已重新傳送。請查看 Telegram。';

  @override
  String get telegramEnterPassword => '請輸入您的密碼。';

  @override
  String get telegramOtherDeviceTitle => '使用其他方式登入';

  @override
  String get telegramOtherDeviceMessage => '尚不支援 QR 碼登入。請返回並使用手機驗證碼登入。';

  @override
  String get telegramRegistrationTitle => '需要註冊';

  @override
  String get telegramRegistrationMessage => 'Telegram 要求註冊此號碼。此版本無法完成註冊。請返回並嘗試其他號碼。';

  @override
  String get telegramFinishingSignIn => '正在完成登入...';

  @override
  String get telegramSignInEndedTitle => 'Telegram 登入已結束';

  @override
  String get telegramSignInEndedMessage => '此次登入已結束。請返回並再試一次。';

  @override
  String get telegramConnecting => '正在連線到 Telegram...';

  @override
  String get telegramCredentialsSubtitle => '輸入您自己的 Telegram 應用程式資訊以繼續。';

  @override
  String get telegramLegalDisclosure => 'Orbit 與 Telegram 沒有關聯。';

  @override
  String get telegramOpenApiPage => '開啟 my.telegram.org';

  @override
  String get telegramApiSteps => '1. 在瀏覽器中登入。\n2. 開啟 API development tools 並建立應用程式。\n3. 複製 API ID，再複製 API hash。返回後 Orbit 會自動填入。';

  @override
  String get telegramApiIdLabel => 'API ID';

  @override
  String get telegramApiHashLabel => 'API Hash';

  @override
  String get telegramApiFreeNote => '可在 my.telegram.org 為您自己的應用程式免費取得';

  @override
  String get telegramContinue => '繼續';

  @override
  String get telegramPhoneTitle => '輸入您的電話號碼';

  @override
  String get telegramPhoneSubtitle => 'Telegram 會傳送驗證碼到此號碼。';

  @override
  String get telegramPhoneLabel => '電話號碼';

  @override
  String get telegramCountryCode => '國家/地區代碼';

  @override
  String get telegramCountrySearch => '搜尋國家/地區或代碼';

  @override
  String get telegramSendCode => '傳送驗證碼';

  @override
  String get telegramCodeTitle => '輸入驗證碼';

  @override
  String get telegramCodeSubtitle => '輸入 Telegram 傳送給您的驗證碼。';

  @override
  String get telegramCodeLabel => '驗證碼';

  @override
  String get telegramResendCode => '重新傳送驗證碼';

  @override
  String get telegramVerifyCode => '驗證';

  @override
  String get telegramPasswordTitle => '輸入您的密碼';

  @override
  String get telegramPasswordSubtitle => '您的帳號設有兩步驟驗證密碼。';

  @override
  String telegramPasswordHint(String hint) {
    return '提示：$hint';
  }

  @override
  String get telegramPasswordLabel => '密碼';

  @override
  String get telegramSignInButton => '登入';

  @override
  String get telegramConnectingButton => '正在連線...';

  @override
  String get libraryImportTooltip => '匯入檔案';

  @override
  String get libraryImport => '匯入';

  @override
  String get libraryLoadMoreFailed => '無法載入更多。點一下以重試。';

  @override
  String get libraryOptionsTooltip => '檔案庫選項';

  @override
  String get libraryNewFolder => '新增資料夾';

  @override
  String get libraryRewindThisFolder => '回溯此資料夾';

  @override
  String get librarySearchTooltip => '搜尋';

  @override
  String get librarySearchPlaceholder => '搜尋檔案';

  @override
  String libraryEncryptedOnPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '已在此$_temp0上加密';
  }

  @override
  String libraryEncryptedSemantics(String device, String files, String folders) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '已在此$_temp0上加密，$files，$folders。開啟健康狀態。';
  }

  @override
  String libraryCategorySemantics(String label, String count, String page) {
    return '$label，$count。開啟「$page」頁面。';
  }

  @override
  String get homeCategoriesTitle => '類別';

  @override
  String get homeViewAll => '查看全部';

  @override
  String get homeCategoryApps => '應用程式';

  @override
  String get homeCollectionsTitle => '集錦';

  @override
  String get homeSafeFolder => '安全資料夾';

  @override
  String get homeSafeFolderSoon => '安全資料夾即將推出';

  @override
  String get libraryShowListTooltip => '以清單顯示';

  @override
  String get libraryShowGridTooltip => '以格狀顯示';

  @override
  String get libraryVaultOpenFailed => '無法開啟已儲存的保險庫。';

  @override
  String get libraryLoadFailed => '無法載入檔案庫。';

  @override
  String get libraryEmptyTitle => '這裡還沒有內容';

  @override
  String libraryEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '點一下「匯入」以加入檔案。檔案在儲存前會先在此$_temp0上加密，因此您的資料夾僅此裝置可見。';
  }

  @override
  String libraryMoreActionsTooltip(String name) {
    return '$name 的更多動作';
  }

  @override
  String get librarySaveCopy => '儲存副本';

  @override
  String get libraryRenameNameLabel => '名稱';

  @override
  String get libraryRenamed => '已重新命名。';

  @override
  String get libraryRenameFailed => '無法重新命名該項目。';

  @override
  String get librarySaveCopyDialogTitle => '將副本儲存到';

  @override
  String librarySaved(String name) {
    return '已儲存 $name。';
  }

  @override
  String get librarySaveFailed => '無法儲存該檔案。';

  @override
  String get libraryFilePickerFailed => '無法開啟檔案選擇器。';

  @override
  String get libraryCouldNotReadFile => '無法讀取該檔案。';

  @override
  String libraryAddedFiles(int added) {
    return '已將 $added 個檔案加入傳輸';
  }

  @override
  String libraryAddedSomeFiles(int added, int total) {
    return '已將 $added / $total 個檔案加入傳輸';
  }

  @override
  String get libraryFolderNameLabel => '資料夾名稱';

  @override
  String get libraryFolderCreated => '已建立資料夾。';

  @override
  String get libraryFolderCreateFailed => '無法建立資料夾。';

  @override
  String get movedToTrash => '已移到垃圾桶。';

  @override
  String get libraryDeleteFailed => '無法刪除該項目。';

  @override
  String libraryRestored(String name) {
    return '已還原 $name。';
  }

  @override
  String get libraryRestoreFailed => '無法還原該項目。';

  @override
  String get detailsType => '類型';

  @override
  String get detailsSize => '大小';

  @override
  String get detailsLocation => '位置';

  @override
  String get detailsModified => '修改時間';

  @override
  String get detailsStored => '儲存';

  @override
  String get detailsEncryptedBeforeStorage => '儲存前已加密';

  @override
  String detailsFileType(String type) {
    return '$type 檔案';
  }

  @override
  String get categoryLoadFailedTitle => '無法載入檔案';

  @override
  String categoryLoadFailedBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '無法讀取此$_temp0上的檔案庫。請再試一次。';
  }

  @override
  String get categoryBackToLibrary => '返回檔案庫';

  @override
  String get categoryEmptyBody => '所有資料夾中屬於此類別的檔案會顯示在這裡，最新的在最前面。';

  @override
  String get categoryEmptyImages => '還沒有圖片';

  @override
  String get categoryEmptyVideos => '還沒有影片';

  @override
  String get categoryEmptyAudio => '還沒有音訊';

  @override
  String get categoryEmptyDocuments => '還沒有文件';

  @override
  String get categoryEmptyOther => '還沒有其他檔案';

  @override
  String get categoryEmptyAll => '還沒有檔案';

  @override
  String get categoryToday => '今天';

  @override
  String get categoryYesterday => '昨天';

  @override
  String get recentEarlier => '更早';

  @override
  String daysAgo(int days) {
    return '$days 天前';
  }

  @override
  String get monthJan => '1月';

  @override
  String get monthFeb => '2月';

  @override
  String get monthMar => '3月';

  @override
  String get monthApr => '4月';

  @override
  String get monthMay => '5月';

  @override
  String get monthJun => '6月';

  @override
  String get monthJul => '7月';

  @override
  String get monthAug => '8月';

  @override
  String get monthSep => '9月';

  @override
  String get monthOct => '10月';

  @override
  String get monthNov => '11月';

  @override
  String get monthDec => '12月';

  @override
  String get weekdayMonShort => '週一';

  @override
  String get weekdayTueShort => '週二';

  @override
  String get weekdayWedShort => '週三';

  @override
  String get weekdayThuShort => '週四';

  @override
  String get weekdayFriShort => '週五';

  @override
  String get weekdaySatShort => '週六';

  @override
  String get weekdaySunShort => '週日';

  @override
  String get recentLoadFailed => '無法載入最近的檔案。';

  @override
  String get recentEmptyTitle => '沒有最近的檔案';

  @override
  String get recentEmptyBody => '您匯入到任何資料夾的檔案都會顯示在這裡，最新的在最前面。';

  @override
  String get recentBrowseLibrary => '瀏覽檔案庫';

  @override
  String get searchHint => '搜尋名稱';

  @override
  String get searchClearTooltip => '清除搜尋';

  @override
  String get searchEmptyTitle => '搜尋您的保險庫';

  @override
  String searchEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '輸入名稱進行搜尋。比對過程只在此$_temp0上進行。';
  }

  @override
  String get searchRecent => '最近搜尋';

  @override
  String get searchSuggestionsTitle => '您可能在找';

  @override
  String get searchFiltersTitle => '篩選';

  @override
  String get searchByNameOnly => '僅依名稱搜尋';

  @override
  String get utilitiesTitle => '公用程式';

  @override
  String get searchFailedTitle => '無法搜尋。';

  @override
  String get searchFailedBody => '請稍後再試。';

  @override
  String get searchNoMatchesTitle => '沒有相符項目。';

  @override
  String get searchNoMatchesBody => '請嘗試較短的開頭或其他名稱。';

  @override
  String get trashLoadFailed => '無法載入垃圾桶。';

  @override
  String get trashEmptyTitle => '垃圾桶是空的。';

  @override
  String get trashEmptyBody => '已刪除的檔案會留在這裡，直到您還原或永久刪除。';

  @override
  String get trashPurge => '徹底刪除';

  @override
  String get trashDeleteConfirmTitle => '要永久刪除嗎？';

  @override
  String get deleteConfirmTitle => '要移到垃圾桶嗎？';

  @override
  String get deleteConfirmAction => '移到垃圾桶';

  @override
  String deleteConfirmSingleBody(String name) {
    return '$name 將移到垃圾桶。您之後可以還原。';
  }

  @override
  String deleteConfirmManyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目將移到垃圾桶。您之後可以還原。',
    );
    return '$_temp0';
  }

  @override
  String get exportConfirmTitle => '要匯出解密檔案嗎？';

  @override
  String get exportConfirmBody => '每個檔案都會以明文寫入您選擇的資料夾。該解密副本會留在保險庫之外，直到您將其刪除。';

  @override
  String get exportConfirmAction => '選擇資料夾';

  @override
  String get cameraFolderRemoveConfirmTitle => '要移除相機資料夾嗎？';

  @override
  String cameraFolderRemoveConfirmBody(String path) {
    return '$path 將停止自動匯入。';
  }

  @override
  String get cancelUploadConfirmTitle => '要取消上傳嗎？';

  @override
  String cancelUploadConfirmBody(String name) {
    return '$name 將停止上傳，未完成的傳輸資料會被捨棄。';
  }

  @override
  String trashDeleteConfirmBody(String name) {
    return '$name 及其中的所有內容將被刪除。此動作無法復原。';
  }

  @override
  String trashDeleted(String name) {
    return '已刪除 $name。';
  }

  @override
  String get trashPurgeFailed => '無法徹底刪除該項目。';

  @override
  String get rewindTitle => '回溯';

  @override
  String get rewindLoadFailed => '無法載入歷史記錄。';

  @override
  String get rewindEmptyTitle => '還沒有歷史記錄。';

  @override
  String get rewindEmptyBody => '您對此資料夾所做的變更會顯示在這裡。';

  @override
  String get rewindNothingAtTime => '此時該資料夾中沒有任何內容。';

  @override
  String get rewindRestoreName => '還原名稱';

  @override
  String get rewindDeleted => '已刪除';

  @override
  String rewindRenamedTo(String name) {
    return '已重新命名為 $name。';
  }

  @override
  String get rewindRenameFailed => '無法重新命名該項目。';

  @override
  String get healthRepairNone => '沒有可修復的分塊。校驗資料可能遺失或已損壞。';

  @override
  String get healthRepairedOne => '已透過校驗資料修復 1 個分塊。';

  @override
  String healthRepairedMany(int count) {
    return '已透過校驗資料修復 $count 個分塊。';
  }

  @override
  String get healthRepairFailed => '無法完成修復。請再試一次。';

  @override
  String get healthUnknownFile => '未知檔案';

  @override
  String get healthScanningButton => '正在掃描...';

  @override
  String get healthScanAgain => '重新掃描';

  @override
  String get healthPartsChecked => '已檢查的分塊';

  @override
  String get healthMissing => '遺失';

  @override
  String get healthUnreadable => '無法讀取';

  @override
  String get healthMissingStatus => '遺失';

  @override
  String get healthUnreadableStatus => '無法讀取';

  @override
  String get healthIssuesSection => '問題';

  @override
  String get healthParityInfo => 'Orbit 會為多分塊檔案儲存校驗資料。修復時會用剩餘分塊和校驗資料重建遺失的分塊。如果校驗資料遺失或缺少的分塊過多，Orbit 會如實提示且不做任何變更。';

  @override
  String get healthRepairing => '正在修復...';

  @override
  String get healthRepairButton => '修復遺失的分塊';

  @override
  String get healthStatusFailed => '無法完成掃描。請再試一次。';

  @override
  String get healthStatusChecking => '正在檢查已儲存的分塊...';

  @override
  String get healthStatusNotChecked => '尚未檢查。';

  @override
  String get healthStatusNothingToCheck => '目前沒有可檢查的內容。';

  @override
  String get healthStatusAllIntact => '所有已檢查的分塊均完好。';

  @override
  String get healthStatusOneNeedsAttention => '1 個分塊需要注意。';

  @override
  String healthStatusManyNeedAttention(int count) {
    return '$count 個分塊需要注意。';
  }

  @override
  String get healthLastCheckedReading => '僅讀取本機密文。';

  @override
  String get healthLastCheckedImportThenScan => '請先匯入檔案，再重新掃描。';

  @override
  String healthLastChecked(String time) {
    return '上次檢查：$time';
  }

  @override
  String get healthRingSemanticsNoParts => '保險庫健康狀態，尚未檢查任何分塊';

  @override
  String healthRingSemanticsPercent(int percent) {
    return '保險庫健康狀態，已驗證 $percent%';
  }

  @override
  String get healthVerified => '已驗證';

  @override
  String healthPartStatus(int number, String status) {
    return '分塊 $number · $status';
  }

  @override
  String healthPartStatusWithDetail(int number, String status, String detail) {
    return '分塊 $number · $status · $detail';
  }

  @override
  String get viewerOpenFailed => '無法開啟此檔案。';

  @override
  String get viewerOpeningFile => '正在開啟檔案';

  @override
  String get viewerShowImageFailed => '無法顯示此圖片。';

  @override
  String get viewerReadFileFailed => '無法讀取此檔案。';

  @override
  String get viewerBinaryTooBigTitle => '此檔案過大，無法預覽';

  @override
  String viewerBinaryTooBigBody(String size) {
    return '這是二進位檔案（$size），沒有可讀內容可顯示。請儲存副本，用其他應用程式開啟。';
  }

  @override
  String get viewerReadingDocument => '正在讀取文件';

  @override
  String get viewerPreviousImage => '上一張圖片';

  @override
  String get viewerNextImage => '下一張圖片';

  @override
  String get viewerDoubleTapZoom => '點兩下可縮放';

  @override
  String get viewerResetZoom => '重設縮放';

  @override
  String viewerPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String viewerPageSemantics(int current, int total, String name) {
    return '第 $current 張圖片，共 $total 張，$name';
  }

  @override
  String get viewerDeleteFailed => '無法刪除該檔案。';

  @override
  String get viewerRestoreFailed => '無法還原該檔案。';

  @override
  String transfersActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個進行中',
    );
    return '$_temp0';
  }

  @override
  String get transfersLoadFailed => '無法載入傳輸。';

  @override
  String get transfersEmptyTitle => '沒有正在傳輸的內容';

  @override
  String get transfersEmptyBody => '您匯入的檔案會顯示在這裡。上傳在 Orbit 開啟時進行，離開此畫面也會保留進度。';

  @override
  String get transfersBrowseLibrary => '瀏覽檔案庫';

  @override
  String get transfersActionUnavailable => '該動作目前無法使用。';

  @override
  String get transfersCompletedSection => '已完成';

  @override
  String get transfersPreparing => '正在準備';

  @override
  String get transfersStateUploading => '正在上傳';

  @override
  String get transfersStateWaiting => '等待中';

  @override
  String get transfersStatePaused => '已暫停';

  @override
  String get transfersStateFailed => '失敗';

  @override
  String get transfersStateComplete => '完成';

  @override
  String get transfersStateCancelled => '已取消';

  @override
  String get transfersEstimating => '正在估算';

  @override
  String transfersSpeedLeft(String speed, String eta) {
    return '$speed · 剩餘 $eta';
  }

  @override
  String transfersPartsProgress(int done, int total) {
    return '$done / $total 個分塊';
  }

  @override
  String transfersBytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get transfersPausing => '正在暫停…';

  @override
  String get transfersResuming => '正在繼續…';

  @override
  String get transfersCancelling => '正在取消…';

  @override
  String get transfersRetrying => '正在重試…';

  @override
  String get transfersPrioritizing => '正在優先處理…';

  @override
  String get transferPause => '暫停';

  @override
  String get transferResume => '繼續';

  @override
  String get transferPrioritize => '優先';

  @override
  String transferCancelSemantics(String name) {
    return '取消上傳 $name';
  }

  @override
  String transferPauseSemantics(String name) {
    return '暫停上傳 $name';
  }

  @override
  String transferPrioritizeSemantics(String name) {
    return '優先上傳 $name';
  }

  @override
  String transferResumeSemantics(String name) {
    return '繼續上傳 $name';
  }

  @override
  String transferRetrySemantics(String name) {
    return '重試上傳 $name';
  }

  @override
  String get filterAll => '全部';

  @override
  String get filterImages => '圖片';

  @override
  String get filterVideos => '影片';

  @override
  String get filterAudio => '音訊';

  @override
  String get filterDocuments => '文件';

  @override
  String get filterOther => '其他';

  @override
  String get settingsOcrTitle => '裝置端 OCR';

  @override
  String settingsOcrSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '在此$_temp0上辨識相片和 PDF 中的文字。文字和標籤儲存在您的加密資料庫中，不會傳送到伺服器。';
  }

  @override
  String get settingsOcrSemantics => '裝置端 OCR';

  @override
  String get settingsOcrSaveFailed => '無法儲存 OCR 設定。';

  @override
  String get settingsResilienceSection => '容錯';

  @override
  String get settingsResilientTitle => '容錯模式';

  @override
  String get settingsResilientSubtitle => '在第二個 Telegram 私人頻道中儲存加密校驗分片，以便重建遺失的分塊。適用於使用 Telegram 備份的保險庫。重新開啟保險庫後生效。';

  @override
  String get settingsResilientSemantics => '容錯模式';

  @override
  String get settingsResilientSaveFailed => '無法儲存容錯模式設定。';

  @override
  String get viewerOcrTooltip => '辨識文字';

  @override
  String get ocrSheetTitle => '裝置端 OCR';

  @override
  String ocrNotice(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '在此$_temp0上執行。辨識出的文字和標籤儲存在您加密的保險庫資料庫中。';
  }

  @override
  String get ocrScanning => '正在此裝置上讀取文字...';

  @override
  String get ocrUnavailable => '此裝置不支援裝置端 OCR。';

  @override
  String get ocrFailed => '無法從此檔案讀取文字。';

  @override
  String get ocrEmpty => '此檔案中找不到文字。';

  @override
  String get ocrBusy => 'OCR 已在執行。';

  @override
  String get ocrRecognizedText => '辨識出的文字';

  @override
  String get ocrTagsLabel => '標籤';

  @override
  String get ocrTagFieldHint => '新增標籤';

  @override
  String get ocrTagAddTooltip => '新增標籤';

  @override
  String ocrRemoveTagSemantics(String tag) {
    return '移除標籤 $tag';
  }

  @override
  String get ocrScanAgain => '重新掃描';

  @override
  String ocrSaveFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '無法在此$_temp0上儲存標籤。';
  }

  @override
  String get ocrSave => '儲存';

  @override
  String ocrSaved(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '已儲存在此$_temp0上。';
  }

  @override
  String get actionMove => '移動';

  @override
  String get actionCopy => '複製';

  @override
  String get actionShare => '分享';

  @override
  String get actionOpen => '開啟';

  @override
  String get actionOpenWith => '開啟方式';

  @override
  String get actionHistory => '歷史記錄';

  @override
  String get actionFavorite => '加入最愛';

  @override
  String get actionHide => '封存';

  @override
  String get actionCompress => '壓縮';

  @override
  String get actionSelectAll => '全選';

  @override
  String get actionClearAll => '全部清除';

  @override
  String get actionCloseSelection => '關閉選取';

  @override
  String get actionUnlock => '解鎖';

  @override
  String get actionGo => '前往';

  @override
  String get actionDone => '完成';

  @override
  String get actionClear => '清除';

  @override
  String selectionCount(int count) {
    return '已選取 $count 項';
  }

  @override
  String commonVaultPath(String path) {
    return '保險庫 / $path';
  }

  @override
  String libraryLocationPath(String path) {
    return '檔案庫 / $path';
  }

  @override
  String get detailsCreated => '建立時間';

  @override
  String get sidebarQuickAccess => '快速存取';

  @override
  String get favoritesTitle => '我的最愛';

  @override
  String get sidebarCategories => '類別';

  @override
  String get hiddenItemsTitle => '封存';

  @override
  String get storageTitle => '儲存空間';

  @override
  String get sidebarRecentFolders => '最近的資料夾';

  @override
  String hiddenItemShown(String name) {
    return '$name 已回到檔案庫。';
  }

  @override
  String get hiddenUnhideFailed => '無法從封存中還原該項目。';

  @override
  String get hiddenEmptyTitle => '封存是空的';

  @override
  String get hiddenEmptyBody => '您從檔案庫移到封存的項目會列在這裡。';

  @override
  String get favoritesEmptyTitle => '還沒有最愛項目';

  @override
  String get favoritesEmptyBody => '為檔案和資料夾加上星號，即可在這裡找到。';

  @override
  String get hiddenUnhideButton => '取消封存';

  @override
  String get hiddenItemSubtitle => '已封存';

  @override
  String get libraryHideFromLibrary => '移到封存';

  @override
  String get historyOpFolderCreated => '已建立資料夾';

  @override
  String get historyOpVersionAdded => '已新增版本';

  @override
  String get historyOpFileAdded => '已新增檔案';

  @override
  String historyOpAdded(String name) {
    return '已新增 $name';
  }

  @override
  String get historyOpRenamed => '已重新命名';

  @override
  String historyOpRenamedTo(String name) {
    return '已重新命名為 $name';
  }

  @override
  String get historyOpMoved => '已移動';

  @override
  String get historyOpMovedToTrashLower => '已移到垃圾桶';

  @override
  String get historyOpMovedToTrash => '已移到垃圾桶';

  @override
  String get historyOpRestored => '已還原';

  @override
  String get historyOpRestoredFromTrash => '已從垃圾桶還原';

  @override
  String get historyOpPermanentlyDeleted => '已永久刪除';

  @override
  String get historyOpDeletedPermanently => '已永久刪除';

  @override
  String get historyOpCreatedFolder => '已建立資料夾';

  @override
  String get historyOpImportedFile => '已匯入檔案';

  @override
  String get historyLoadFailedTitle => '無法載入歷史記錄';

  @override
  String get historyEmptyTitle => '還沒有歷史記錄';

  @override
  String get historyEmptyBody => '對此項目的變更會顯示在這裡。';

  @override
  String get favoriteRemove => '從最愛中移除';

  @override
  String get favoriteAdd => '加入最愛';

  @override
  String get favoriteRemoveShort => '取消最愛';

  @override
  String get libraryBrowseArchive => '瀏覽壓縮檔';

  @override
  String get batchRenameTitle => '批次重新命名';

  @override
  String batchSelected(int count) {
    return '已選取 $count 個項目';
  }

  @override
  String get batchPrefixLabel => '前置字串';

  @override
  String get batchSuffixLabel => '後置字串';

  @override
  String get batchAddNumbering => '加入編號';

  @override
  String get batchStartAtLabel => '起始編號';

  @override
  String batchRenamedMany(int count) {
    return '已重新命名 $count 個項目。';
  }

  @override
  String get batchRenameFailed => '無法重新命名這些項目。';

  @override
  String movedCountToTrash(int count) {
    return '已將 $count 個項目移到垃圾桶。';
  }

  @override
  String restoredCountItems(int count) {
    return '已還原 $count 個項目。';
  }

  @override
  String get hiddenFromLibrary => '已移到封存。';

  @override
  String hiddenCountItems(int count) {
    return '已將 $count 個項目移到封存。';
  }

  @override
  String get libraryHideFailed => '無法將該項目移到封存。';

  @override
  String get favoriteAdded => '已加入最愛。';

  @override
  String get favoriteRemoved => '已從最愛中移除。';

  @override
  String get favoriteUpdateFailed => '無法更新最愛。';

  @override
  String get shareOutsideTitle => '要分享到 Orbit 之外嗎？';

  @override
  String shareCountTitle(int count) {
    return '要分享 $count 個檔案嗎？';
  }

  @override
  String shareCountOutsideTitle(int count) {
    return '要將 $count 個檔案分享到 Orbit 之外嗎？';
  }

  @override
  String get openOutsideTitle => '要在 Orbit 之外開啟嗎？';

  @override
  String get outboundConfirmBody => 'Orbit 會將明文副本解密到暫存資料夾，以便其他應用程式讀取。該明文在保險庫之外期間不受 Orbit 加密保護。';

  @override
  String recentShareConfirmBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '這會將明文副本解密到 Orbit 的暫存應用程式儲存空間，其他應用程式可以在那裡讀取。副本保留在此$_temp0上。';
  }

  @override
  String get shareSelectFiles => '請選取要分享的檔案。';

  @override
  String get shareUnavailable => '目前無法分享。';

  @override
  String get shareFilesFailed => '無法分享這些檔案。';

  @override
  String get openFileNoApp => '沒有應用程式可以開啟該檔案。';

  @override
  String get openFileFailed => '無法開啟該檔案。';

  @override
  String get shareFileFailed => '無法分享該檔案。';

  @override
  String get compressProgressSingle => '正在壓縮…';

  @override
  String compressProgressMany(int count) {
    return '正在壓縮 $count 個項目…';
  }

  @override
  String compressCreated(String name) {
    return '已建立 $name。';
  }

  @override
  String get compressFailed => '無法建立 ZIP 壓縮檔。';

  @override
  String libraryMovedToFolder(String name) {
    return '已移到 $name。';
  }

  @override
  String get libraryMoveFailed => '無法移動該項目。';

  @override
  String get libraryFolderUnavailable => '該資料夾已無法使用。';

  @override
  String get pickerMoveToTitle => '移動到';

  @override
  String get pickerCopyToTitle => '複製到';

  @override
  String get pickerMoveHere => '移動到此處';

  @override
  String get pickerCopyHere => '複製到此處';

  @override
  String get pickerNoFolders => '此處沒有資料夾';

  @override
  String get pickerLoadFailed => '無法載入資料夾。';

  @override
  String pickerMovedOne(String destination) {
    return '已將 1 個項目移到 $destination。';
  }

  @override
  String pickerMovedMany(int count, String destination) {
    return '已將 $count 個項目移到 $destination。';
  }

  @override
  String pickerCopiedOne(String destination) {
    return '已將 1 個項目複製到 $destination。';
  }

  @override
  String pickerCopiedMany(int count, String destination) {
    return '已將 $count 個項目複製到 $destination。';
  }

  @override
  String get pickerMoveFailed => '無法移動這些項目。';

  @override
  String get pickerCopyFailed => '無法複製這些項目。';

  @override
  String get archiveEmptyTitle => '空的壓縮檔';

  @override
  String get archiveEmptyBody => '此 ZIP 檔案中沒有可解壓縮的項目。';

  @override
  String get archiveExtractionComplete => '解壓縮完成';

  @override
  String archiveMoreErrors(int count) {
    return '還有 $count 個';
  }

  @override
  String get archiveOpenLibrary => '開啟檔案庫';

  @override
  String get archiveOpenFailedTitle => '無法開啟壓縮檔';

  @override
  String get archiveReadFailed => '無法讀取此壓縮檔。';

  @override
  String archiveExtractingProgress(int done, int total) {
    return '正在解壓縮 $done/$total';
  }

  @override
  String get archiveExtracting => '正在解壓縮…';

  @override
  String get archiveExtractAll => '全部解壓縮';

  @override
  String archiveEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String archiveExtractedSummary(String files, String folders) {
    return '已解壓縮 $files和 $folders。';
  }

  @override
  String archiveSkippedSummary(String entries) {
    return '已略過 $entries。';
  }

  @override
  String archiveMoreErrorsInline(int count) {
    return '（還有 $count 個）';
  }

  @override
  String get storageEmptyTitle => '尚未使用儲存空間';

  @override
  String get storageEmptyBody => '您加入的檔案會顯示在這裡，包括大小、資料夾和重複項目。';

  @override
  String get storageLoadFailed => '無法載入儲存空間詳細資訊。';

  @override
  String get storageStoredInVault => '已儲存在您的保險庫中';

  @override
  String get storageInTrash => '在垃圾桶中';

  @override
  String get storageInTrashSubtitle => '已刪除的檔案會保留到清空垃圾桶為止。';

  @override
  String get storageByCategory => '依類別';

  @override
  String get storageByFolder => '依資料夾';

  @override
  String get storageNoLiveFolders => '還沒有使用中的資料夾。';

  @override
  String get storageVaultRoot => '保險庫根目錄';

  @override
  String get storageLargestFiles => '最大的檔案';

  @override
  String get storageNoFiles => '還沒有檔案。';

  @override
  String get storageDuplicates => '重複項目';

  @override
  String get storageNoDuplicates => '沒有重複的檔案。';

  @override
  String storageCopiesEach(int count, String size) {
    return '$count 個副本 · 每個 $size';
  }

  @override
  String storageReclaim(String size) {
    return '可釋出 $size';
  }

  @override
  String get tagsRenameTitle => '重新命名標籤';

  @override
  String get tagsTagNameLabel => '標籤名稱';

  @override
  String get tagsNameEmpty => '標籤名稱不能空白。';

  @override
  String get tagsRenamed => '已重新命名標籤。';

  @override
  String get tagsNothingToRename => '沒有可重新命名的內容。';

  @override
  String get tagsRenameFailed => '無法重新命名該標籤。';

  @override
  String get tagsDeleteConfirmTitle => '要刪除標籤嗎？';

  @override
  String tagsDeleteConfirmBody(String files) {
    return '要從 $files中移除此標籤嗎？檔案會保留在您的保險庫中。';
  }

  @override
  String get tagsDeleted => '已刪除標籤。';

  @override
  String get tagsDeleteFailed => '無法刪除該標籤。';

  @override
  String tagsFilesSheetTitle(String tag) {
    return '含有標籤「$tag」的檔案';
  }

  @override
  String get tagsFilesLoadFailed => '無法載入此標籤的檔案。';

  @override
  String get tagsFilesEmpty => '找不到含有此標籤的檔案。';

  @override
  String get tagsSearchHint => '搜尋標籤';

  @override
  String get tagsLoadFailed => '無法載入標籤。';

  @override
  String get tagsEmptyTitle => '還沒有標籤';

  @override
  String get tagsEmptyBody => '由 OCR 建立或加到檔案的標籤會顯示在這裡。';

  @override
  String get tagsNoMatchesTitle => '沒有相符的標籤';

  @override
  String get tagsNoMatchesBody => '請嘗試較短的搜尋字詞。';

  @override
  String get tagsDeleteTooltip => '刪除標籤';

  @override
  String get searchThisFolder => '此資料夾';

  @override
  String get searchDateAny => '任何日期';

  @override
  String get searchDateWeek => '本週';

  @override
  String get searchSizeAny => '任何大小';

  @override
  String get searchSizeSmall => '小';

  @override
  String get searchSizeLarge => '大';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個結果',
    );
    return '$_temp0';
  }

  @override
  String get searchFirstResultsHint => '顯示前 200 個結果';

  @override
  String get trashEmptyAction => '清空垃圾桶';

  @override
  String get trashEmptyConfirmTitle => '要清空垃圾桶嗎？';

  @override
  String trashEmptyConfirmBody(String items) {
    return '要永久刪除 $items嗎？此動作無法復原。';
  }

  @override
  String trashPurgeSelectedBody(int count) {
    return '要永久刪除 $count 個項目嗎？此動作無法復原。';
  }

  @override
  String get trashEmptied => '已清空垃圾桶。';

  @override
  String get trashEmptyFailed => '無法清空垃圾桶。';

  @override
  String trashDeletedCount(int count) {
    return '已刪除 $count 個項目。';
  }

  @override
  String get viewerActionsSyncNote => '變更會同步到您的加密保險庫。';

  @override
  String get viewerDetailsFormat => '格式';

  @override
  String get viewerDetailsUnavailable => '無法取得';

  @override
  String get viewerDetailsReading => '正在讀取…';

  @override
  String get viewerDetailsDimensions => '尺寸';

  @override
  String get viewerSettingsTitle => '檢視器設定';

  @override
  String viewerThumbnailSemantics(int current, int total, String name) {
    return '顯示第 $current 張圖片，共 $total 張，$name';
  }

  @override
  String get viewerSettingsTooltip => '檢視器設定';

  @override
  String get viewerFilmstripTitle => '縮圖列';

  @override
  String get viewerFilmstripBody => '在動作列上方顯示相鄰縮圖。';

  @override
  String get viewerAutoplayTitle => '自動播放影片';

  @override
  String get viewerAutoplayBody => '開啟影片後立即播放。';

  @override
  String get viewerLoopTitle => '循環播放影片';

  @override
  String get viewerLoopBody => '影片結束後重新播放。';

  @override
  String get viewerSettingsSaveFailed => '無法儲存檢視器設定。';

  @override
  String get viewerFileStillSafeInVault => '檔案仍安全地儲存在您的保險庫中。';

  @override
  String get viewerNoMatches => '沒有相符項目';

  @override
  String get findPreviousMatch => '上一個相符項目';

  @override
  String get findNextMatch => '下一個相符項目';

  @override
  String get viewerRotateTooltip => '旋轉';

  @override
  String get viewerMoreTooltip => '更多';

  @override
  String get viewerOpenAsPlaintextTitle => '要以明文開啟嗎？';

  @override
  String get viewerShareAsPlaintextTitle => '要以明文分享嗎？';

  @override
  String viewerPlaintextDialogBody(String name) {
    return '「$name」將解密為 orbit-tmp 中的暫存明文副本，以便其他應用程式使用。';
  }

  @override
  String get documentDecreaseTextSize => '縮小文字';

  @override
  String get documentIncreaseTextSize => '放大文字';

  @override
  String get documentResetTextSize => '重設文字大小';

  @override
  String get documentFindInDocument => '在文件中尋找';

  @override
  String get documentCloseFind => '關閉尋找';

  @override
  String get pdfOnlyWebEmailLinks => '只能開啟網頁和電子郵件連結。';

  @override
  String get pdfOpenExternalLinkTitle => '要開啟外部連結嗎？';

  @override
  String get pdfOpenLinkFailed => '無法開啟連結。';

  @override
  String get pdfOutline => '目錄';

  @override
  String get pdfCloseOutline => '關閉目錄';

  @override
  String get pdfUntitled => '無標題';

  @override
  String get pdfSearchPrompt => '輸入以搜尋此文件';

  @override
  String get pdfSearching => '正在搜尋...';

  @override
  String pdfSearchingFound(int count) {
    return '正在搜尋... 已找到 $count 個';
  }

  @override
  String get pdfOpening => '正在開啟 PDF';

  @override
  String get pdfOpenFailedTitle => '無法開啟此 PDF。';

  @override
  String get pdfPasswordNeededBody => '開啟此 PDF 需要密碼。檔案仍安全地儲存在您的保險庫中。';

  @override
  String get pdfSearchHint => '在文件中搜尋';

  @override
  String get pdfCloseSearch => '關閉搜尋';

  @override
  String get pdfPreviousPage => '上一頁';

  @override
  String get pdfNextPage => '下一頁';

  @override
  String get pdfGoToPage => '前往頁面';

  @override
  String pdfPageIndicator(int page, int pages) {
    return '第 $page 頁，共 $pages 頁';
  }

  @override
  String get pdfDayMode => '日間模式';

  @override
  String get pdfNightMode => '夜間模式';

  @override
  String get pdfPasswordRequired => '需要密碼';

  @override
  String get pdfPasswordWrong => '密碼不正確。請再試一次。';

  @override
  String get pdfPasswordProtected => '此 PDF 受密碼保護。';

  @override
  String get pdfShowPassword => '顯示密碼';

  @override
  String get pdfHidePassword => '隱藏密碼';

  @override
  String pdfPageRangeError(int count) {
    return '請輸入 1 到 $count 之間的頁碼。';
  }

  @override
  String get pdfPageNumberLabel => '頁碼';

  @override
  String get mediaNoFurtherDetails => '沒有更多詳細資訊。';

  @override
  String get mediaPlaybackFailed => '播放失敗。';

  @override
  String get mediaBackgroundStopped => '背景播放已停止';

  @override
  String get mediaPlayingInBackground => '正在背景播放';

  @override
  String get mediaBackgroundUnavailable => '無法背景播放';

  @override
  String get mediaTracksTitle => '音訊和字幕';

  @override
  String get mediaSubtitles => '字幕';

  @override
  String get mediaTracksOff => '關閉';

  @override
  String get mediaNoEmbeddedTracks => '沒有內嵌軌道。';

  @override
  String get mediaPlaybackDetails => '播放詳細資訊';

  @override
  String get mediaOpening => '正在開啟媒體';

  @override
  String mediaCannotPlay(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '此$_temp0無法播放此檔案。';
  }

  @override
  String get mediaUnlockControls => '解鎖控制項';

  @override
  String get mediaLockControls => '鎖定控制項';

  @override
  String get mediaBack10Seconds => '倒轉 10 秒';

  @override
  String get mediaForward10Seconds => '快轉 10 秒';

  @override
  String get mediaMute => '靜音';

  @override
  String get mediaUnmute => '取消靜音';

  @override
  String get mediaPictureInPicture => '子母畫面';

  @override
  String get mediaExitFullscreen => '結束全螢幕';

  @override
  String get mediaFullscreen => '全螢幕';

  @override
  String get mediaReplay => '重播';

  @override
  String get mediaPlay => '播放';

  @override
  String get mediaStopBackground => '停止背景播放';

  @override
  String get mediaPlayInBackground => '背景播放';

  @override
  String get mediaPlaybackSpeed => '播放速度';

  @override
  String get mediaFitContain => '完整顯示';

  @override
  String get mediaFitCover => '裁切填滿';

  @override
  String get mediaFitFill => '延展填滿';

  @override
  String mediaFitHint(String fit) {
    return '畫面：$fit';
  }

  @override
  String mediaVideoFitTooltip(String fit) {
    return '影片畫面：$fit';
  }

  @override
  String mediaVolumeHint(int percent) {
    return '音量 $percent%';
  }

  @override
  String mediaBrightnessHint(int percent) {
    return '亮度 $percent%';
  }

  @override
  String get mediaOrientationTooltip => '螢幕方向';

  @override
  String get mediaOrientationAuto => '自動旋轉';

  @override
  String get mediaOrientationPortrait => '直向';

  @override
  String get mediaOrientationLandscape => '橫向';

  @override
  String mediaOrientationHint(String mode) {
    return '方向：$mode';
  }

  @override
  String get lockUnlockTitle => '解鎖 Orbit';

  @override
  String get lockSubtitle => 'Orbit 已鎖定';

  @override
  String get lockDescription => '驗證螢幕鎖定以開啟您的保險庫。';

  @override
  String get lockScreenBody => '驗證螢幕鎖定以存取您的保險庫。';

  @override
  String get lockAuthCanceled => '已取消驗證。請再試一次。';

  @override
  String get settingsAppLockSaveFailed => '無法儲存應用程式鎖定設定。';

  @override
  String settingsAppLockNoScreenLock(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '請先在$_temp0上設定螢幕鎖定。';
  }

  @override
  String get settingsAppLockEnableTitle => '啟用應用程式鎖定';

  @override
  String get settingsAppLockConfirmSubtitle => '確認螢幕鎖定';

  @override
  String get settingsAppLockConfirmDescription => '開啟 Orbit 時將需要螢幕鎖定驗證。';

  @override
  String get settingsAppLockVerifyFailed => '無法驗證螢幕鎖定。';

  @override
  String get settingsAppLockTitle => '應用程式鎖定';

  @override
  String get settingsAppLockSubtitle => '開啟 Orbit 時需要螢幕鎖定驗證';

  @override
  String get settingsBlockScreenshotsTitle => '封鎖螢幕截圖';

  @override
  String get settingsBlockScreenshotsSubtitle => '在螢幕截圖和最近使用的應用程式中隱藏 Orbit';

  @override
  String get settingsLockAfter => '鎖定時間';

  @override
  String get settingsLockImmediately => '立即';

  @override
  String get settingsLockOneMinute => '1 分鐘';

  @override
  String get settingsLockFiveMinutes => '5 分鐘';

  @override
  String get settingsDataPrivacySection => '資料與隱私';

  @override
  String get settingsColorSchemeLabel => '色彩配置';

  @override
  String get settingsAccentLabel => '強調色';

  @override
  String get settingsAccentOrbitBlue => 'Orbit 藍';

  @override
  String get settingsAccentDynamic => '動態';

  @override
  String get settingsOpenSourceSection => '開放原始碼與法律資訊';

  @override
  String get settingsSecurityLockOn => '開';

  @override
  String get settingsSecurityLockOff => '關';

  @override
  String get settingsBackupStatusConnected => 'Telegram';

  @override
  String get settingsBackupStatusWifi => 'Wi-Fi';

  @override
  String get settingsBackupStatusLocal => '本機';

  @override
  String settingsOcrShortSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '在此$_temp0上辨識相片和 PDF 中的文字。任何內容都不會離開您的裝置。';
  }

  @override
  String settingsVersionLabel(String version) {
    return '版本 $version';
  }

  @override
  String get librarySortTooltip => '排序';

  @override
  String get librarySortDate => '日期';

  @override
  String get librarySortAscending => '遞增';

  @override
  String get librarySortDescending => '遞減';

  @override
  String get librarySortFoldersFirst => '資料夾優先';

  @override
  String get libraryFilterTooltip => '依類型篩選';

  @override
  String get libraryDragToMoveHint => '拖曳到資料夾即可移動';

  @override
  String get shareFoldersUnsupported => '無法分享資料夾。';

  @override
  String get shareLimitExceeded => '一次最多可分享 50 個檔案。';

  @override
  String get shareOrbitFilesTitle => '分享 Orbit 檔案';

  @override
  String get sharePrepareFailed => '無法準備要分享的檔案。';

  @override
  String trashDeletedOn(String date) {
    return '刪除於 $date';
  }

  @override
  String get homeFoldersTitle => '資料夾';

  @override
  String get welcomeSlide2Title => '您的雲端。沒有中間人。';

  @override
  String welcomeSlide2Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '檔案存放在您自己的 Telegram 私人頻道中，離開$_temp0前就已加密。';
  }

  @override
  String get welcomeSlide3Title => '只有您持有金鑰';

  @override
  String welcomeSlide3Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': '裝置',
        'pc': '裝置',
        'other': '手機',
      },
    );
    return '儲存一次您的 24 個單字，即可在任何$_temp0上開啟保險庫。其他人都無法重設。';
  }

  @override
  String welcomeSlideIndicator(int current, int total) {
    return '第 $current 頁，共 $total 頁';
  }

  @override
  String transfersSummaryLive(int active, int total) {
    return '$active/$total 進行中';
  }

  @override
  String transfersSummaryQueued(int count) {
    return '$count 個排隊中';
  }

  @override
  String transfersSummaryIssue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個問題',
    );
    return '$_temp0';
  }

  @override
  String transfersSummaryDone(int count) {
    return '$count 個已完成';
  }

  @override
  String transfersRateLimitCooldown(int seconds) {
    return 'Telegram 要求 Orbit 暫停 · $seconds 秒後繼續';
  }

  @override
  String get transfersRateLimitHardPaused => '由於長時間或多次觸發速率限制，Telegram 同步已自動暫停以保護您的帳號。請等待幾分鐘後再繼續。';

  @override
  String get transfersRateLimitResume => '繼續';

  @override
  String get telegramCredentialsGuidedSubtitle => '一次性設定（約 60 秒）。建立您自己的免費 Telegram API 金鑰，讓保險庫只在您的帳號下運作。';

  @override
  String get telegramGuideStep1Title => '開啟 Telegram 的開發者頁面';

  @override
  String get telegramGuideStep1Body => '使用電話號碼登入，然後點一下 API development tools。';

  @override
  String get telegramGuideStep2Title => '建立免費的應用程式金鑰';

  @override
  String get telegramGuideStep2Body => '輸入任意 App title 和 Short name（如 OrbitVault），選擇 Android，將 URL 留空，然後點一下 Create application。';

  @override
  String get telegramGuideStep3Title => '複製並返回 Orbit';

  @override
  String get telegramGuideStep3Body => '複製您的 App api_id 和 App api_hash（可兩行一起複製），然後返回 — Orbit 會自動填入。';

  @override
  String get telegramPasteFromClipboard => '從剪貼簿貼上';

  @override
  String get telegramClipboardNothingFound => '剪貼簿中找不到 API ID 或 32 位 API hash。請從 my.telegram.org 複製後再試一次。';

  @override
  String get telegramApiHashInvalidLength => 'API hash 應為 32 個字母和數字。';

  @override
  String get telegramRiskNotice => '使用自己的金鑰可讓您的帳號與共用流量隔離。Telegram 並非官方儲存後端，因此建議使用備用帳號，並另外保留一份備份。';

  @override
  String get settingsTelegramByoTitle => '使用您自己的 Telegram API 金鑰';

  @override
  String get settingsTelegramByoBody => '共用金鑰會匯集所有 Orbit 使用者的流量，增加觸發速率限制和遭封鎖的風險，一旦被限流或撤銷還可能導致同步停止。使用您在 my.telegram.org 免費取得的金鑰，可隔離您的帳號並由您掌控同步。您的檔案和 Orbit Vault 頻道絕不會被刪除 — 您只需確認一次手機驗證碼。';

  @override
  String get settingsTelegramByoAction => '切換到我自己的金鑰';

  @override
  String get settingsTelegramByoConfirmTitle => '要切換到您自己的 API 金鑰嗎？';

  @override
  String get settingsTelegramByoConfirmBody => '個人金鑰比共用金鑰更安全，因為您的流量絕不會與其他 Orbit 使用者混在一起。您的檔案和 Orbit Vault 頻道會完整保留 — 您只需確認一次手機驗證碼。';

  @override
  String get settingsTelegramByoConfirmAction => '繼續';

  @override
  String get settingsTelegramPersonalKeyTitle => '個人 Telegram API 金鑰';

  @override
  String settingsTelegramPersonalKeySubtitle(String lastFour) {
    return '正在使用您自己的金鑰 · API ID ···$lastFour';
  }

  @override
  String get settingsTelegramChangeKeyAction => '更換金鑰';

  @override
  String get settingsTelegramSwitchFailed => '無法切換您的 Telegram API 金鑰。現有的保險庫和檔案沒有變更。請再試一次。';

  @override
  String get errorGeneric => '發生問題。請再試一次。';

  @override
  String get errorEnterName => '請輸入名稱。';

  @override
  String get errorFolderInsideItself => '資料夾不能放入自身。';

  @override
  String get errorChooseLiveFolder => '請選擇一個使用中的資料夾作為目的地。';

  @override
  String get errorExportInsideApp => '請選擇 Orbit 應用程式資料以外的匯出資料夾。';

  @override
  String get errorOnlyTrashPurged => '只能徹底刪除垃圾桶中的項目。';

  @override
  String get errorStagedFileMissing => '待上傳的檔案已遺失。';

  @override
  String get errorDestinationGone => '該目的地資料夾已不存在。';

  @override
  String get errorFileChanged => '該檔案在加入過程中發生了變更。';

  @override
  String get errorFileGone => '該檔案已不存在。';

  @override
  String get errorItemGone => '該項目已不存在。';

  @override
  String get errorNoStoredContent => '此檔案沒有已儲存的內容。';

  @override
  String get errorTypeNotPlayable => '無法播放此類型的檔案。';

  @override
  String errorFileOverLimit(String limit) {
    return '該檔案超過 $limit 的限制。';
  }

  @override
  String errorFilesOverLimit(String limit) {
    return '這些檔案超過 $limit 的限制。';
  }

  @override
  String errorTooManyParts(String limit) {
    return '該檔案需要超過 $limit 個分塊。';
  }

  @override
  String errorZipTooLarge(String limit) {
    return '壓縮檔大於 $limit。';
  }

  @override
  String errorZipExpandsTooLarge(String limit) {
    return '壓縮檔解壓縮後超過 $limit。';
  }

  @override
  String errorZipEntryTooLarge(String limit) {
    return '項目大於 $limit。';
  }

  @override
  String errorZipTooManyEntries(String limit) {
    return '壓縮檔包含超過 $limit 個項目。';
  }

  @override
  String get errorZipInvalid => '這不是有效的 ZIP 壓縮檔。';

  @override
  String get errorZipEncrypted => '不支援加密的 ZIP 壓縮檔。';

  @override
  String get errorZipSymlink => '不支援符號連結項目。';

  @override
  String errorZipUnsafePath(String path) {
    return '已略過不安全的路徑：$path';
  }

  @override
  String get errorCompressNothing => '請至少選取一個要壓縮的項目。';

  @override
  String get errorCompressItemGone => '所選的某個項目已不存在。';

  @override
  String errorCompressTooLarge(String limit) {
    return '所選檔案大於 $limit。';
  }

  @override
  String get bootstrapFailureVaultFolderReconnect => '找不到保險庫資料夾。請重新連接或還原該資料夾，然後再試一次。';

  @override
  String get updateErrorDownload => '無法下載更新。';

  @override
  String get updateErrorFileGone => '已下載的更新已無法使用。';

  @override
  String get updateErrorInstaller => '無法啟動安裝程式。';

  @override
  String get updateErrorVerify => '無法驗證更新。';

  @override
  String get transferFailed => '傳輸失敗。';

  @override
  String transferFloodWait(int seconds) {
    return 'Telegram 要求等待 $seconds 秒。';
  }

  @override
  String get transferNotificationTitle => 'Orbit 正在傳輸';

  @override
  String transferNotificationProgress(int percent) {
    return '已完成 $percent%';
  }

  @override
  String get transferNotificationChannel => '匯入進行時顯示。';

  @override
  String durationSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String durationMinutes(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours 小時 $minutes 分';
  }

  @override
  String dateDayMonth(String weekday, int day, String month) {
    return '$month$day日 $weekday';
  }

  @override
  String dateDayMonthYear(int day, String month, int year) {
    return '$year年$month$day日';
  }

  @override
  String dateMonthYear(String month, int year) {
    return '$year年$month';
  }

  @override
  String mediaTrackNumber(int number) {
    return '軌道 $number';
  }

  @override
  String get previewPasswordTitle => '此文件受密碼保護';

  @override
  String get previewPasswordBody => '移除密碼後即可預覽。';

  @override
  String previewDetected(String format) {
    return '根據檔案內容識別為 $format。';
  }

  @override
  String get previewFileEmpty => '此檔案是空的。';

  @override
  String get previewSvgSource => '正在顯示 SVG 原始碼。';

  @override
  String previewFirstOf(String shown, String total) {
    return '顯示前 $shown，共 $total。';
  }

  @override
  String previewTruncated(int count) {
    return '預覽在 $count 個字元處截斷。';
  }

  @override
  String get previewUnavailable => '此格式無法預覽';

  @override
  String previewHexFirst(int count) {
    return '以十六進位顯示前 $count 個位元組。';
  }

  @override
  String get previewHexHeader => '檔案標頭的十六進位預覽。';

  @override
  String get previewFileTooLarge => '此檔案過大，無法預覽。';

  @override
  String get previewDocumentTooLarge => '此文件過大，無法預覽。';

  @override
  String get previewTooManyParts => '此檔案的組成部分過多，無法預覽。';

  @override
  String get previewDamaged => '無法讀取此文件。它可能已損壞。';

  @override
  String get previewReadDocumentFailed => '無法讀取此文件。';

  @override
  String get previewReadWordFailed => '無法讀取此 Word 文件。';

  @override
  String get previewReadSpreadsheetFailed => '無法讀取此試算表。';

  @override
  String get previewReadPresentationFailed => '無法讀取此簡報。';

  @override
  String get previewReadBookFailed => '無法讀取此書。';

  @override
  String get previewNoText => '找不到可讀文字。';

  @override
  String get previewNoTextLegacy => '在此舊格式檔案中找不到可讀文字。';

  @override
  String get previewNoTextPresentation => '在此簡報中找不到可讀文字。';

  @override
  String get previewLegacyPartial => '舊格式只能部分預覽。';

  @override
  String get previewLegacyParsed => '舊格式。正在顯示擷取的文字。格式和媒體可能遺失。';

  @override
  String get previewLegacyRecovered => '舊格式。正在顯示復原的文字。格式和部分內容可能遺失。';

  @override
  String previewSlidesLimit(int count) {
    return '僅擷取了前 $count 張投影片。';
  }

  @override
  String previewSectionsLimit(int count) {
    return '僅擷取了前 $count 個章節。';
  }

  @override
  String get previewCellsOmitted => '部分工作表、列或儲存格已省略。';

  @override
  String get previewContentOmitted => '部分內容已省略。';

  @override
  String get previewBinaryWorkbook => '從二進位活頁簿擷取的文字。部分內容可能遺失。';

  @override
  String previewSheetName(int number) {
    return '工作表 $number';
  }

  @override
  String localVaultCreate(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '在此$_temp0上建立保險庫';
  }

  @override
  String get localVaultBody => '您的檔案會加密並儲存在您選擇的資料夾中。';

  @override
  String get syncTitle => '與 Telegram 同步';

  @override
  String syncSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '在您自己的 Telegram 私人頻道中保留檔案和資料夾的加密副本。您的檔案仍儲存在此$_temp0上。';
  }

  @override
  String syncOffNote(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '關閉同步時，唯一的副本在此$_temp0上。您可以稍後在「設定」中開啟。';
  }

  @override
  String get syncStatusOff => '關閉';

  @override
  String get syncStatusNotConnected => '未連接 Telegram';

  @override
  String get syncStatusPaused => '已暫停';

  @override
  String get syncStatusSyncing => '正在同步';

  @override
  String get syncStatusWaiting => '等待中';

  @override
  String get syncStatusAttention => '需要處理';

  @override
  String get syncStatusUpToDate => '已是最新';

  @override
  String syncLast(String when) {
    return '上次同步：$when';
  }

  @override
  String syncFirstWarning(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '首次同步完成之前，遺失此$_temp0就代表遺失您的檔案。僅憑復原短語無法找回它們。';
  }

  @override
  String get syncWaitingBody => 'Orbit 會自動重試。';

  @override
  String get syncNotConnectedBody => '登入之前不會上傳任何內容。';

  @override
  String get syncProblemConnection => 'Orbit 無法連接到您的 Telegram 帳號。請檢查網路連線，或重新登入。';

  @override
  String syncProblemElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '此保險庫在其他裝置上被變更。同步已停止，以免遺失這些變更。您在此$_temp0上的檔案是安全的。';
  }

  @override
  String syncProblemUpload(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '上傳持續失敗。您在此$_temp0上的檔案是安全的，Orbit 會繼續嘗試。';
  }

  @override
  String get syncConnect => '連接';

  @override
  String get syncPause => '暫停';

  @override
  String get syncResume => '繼續';

  @override
  String get syncOnConfirmTitle => '要將此保險庫與 Telegram 同步嗎？';

  @override
  String get syncOffTitle => '要關閉同步嗎？';

  @override
  String syncOffBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '您的檔案仍儲存在此$_temp0上。Telegram 上的副本也會保留，但不再更新。';
  }

  @override
  String get syncOffKeep => '保留副本';

  @override
  String get syncOffDelete => '刪除副本';

  @override
  String get syncDeleteTitle => '要刪除 Telegram 上的副本嗎？';

  @override
  String syncDeleteBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '這會從 Telegram 永久刪除加密副本。唯一剩下的副本在此$_temp0上。';
  }

  @override
  String get syncDeleted => '已刪除 Telegram 上的副本。';

  @override
  String get syncDeleteFailed => '同步已關閉，但無法刪除 Telegram 上的副本。請檢查網路連線，然後再試一次。';

  @override
  String get syncDeleteCopy => '刪除 Telegram 上的副本';

  @override
  String keepLocalTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '將檔案保存在此$_temp0上';
  }

  @override
  String keepLocalSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '下載所有內容，使主要副本位於此$_temp0上。之後您可以開啟或關閉同步。';
  }

  @override
  String keepLocalConfirmTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '要將檔案保存在此$_temp0上嗎？';
  }

  @override
  String keepLocalConfirmBody(String device, String size) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return 'Orbit 會將 $size 的加密檔案下載到您的保險庫資料夾並進行檢查。復原短語和 Telegram 副本會保留，同步將預設開啟。\n\n此後，請只在此$_temp0上變更保險庫。其他裝置上的變更不會同步到這裡，並會使同步停止。';
  }

  @override
  String get keepLocalAction => '下載';

  @override
  String get keepLocalProgressTitle => '正在下載您的保險庫';

  @override
  String get keepLocalProgressBody => '請保持 Orbit 開啟。如果停止，保險庫會保持原樣，您可以稍後繼續。完成後 Orbit 會重新載入。';

  @override
  String get keepLocalPreparing => '正在檢查您的保險庫…';

  @override
  String get keepLocalStop => '停止';

  @override
  String get keepLocalStopped => '下載已停止。您的保險庫沒有變化。';

  @override
  String get keepLocalUnfinished => '請先完成或取消「傳輸」中的上傳，然後再試一次。';

  @override
  String keepLocalElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return 'Telegram 上的檔案清單與此$_temp0不一致，可能是其他裝置變更了保險庫。未做任何變更。';
  }

  @override
  String get keepLocalFailed => '無法完成下載。您的保險庫沒有變化。請檢查網路連線和可用空間，然後再試一次以繼續。';

  @override
  String get macHome => '首頁';

  @override
  String get macForward => '往前';

  @override
  String get macShowSidebar => '顯示側邊欄';

  @override
  String get macHideSidebar => '隱藏側邊欄';

  @override
  String get macAdd => '加入';

  @override
  String get macMenuFile => '檔案';

  @override
  String get macMenuEdit => '編輯';

  @override
  String get macMenuView => '顯示方式';

  @override
  String get macMenuGo => '前往';

  @override
  String get macMenuWindow => '視窗';

  @override
  String get macMoveTo => '移動到…';

  @override
  String get macCopyTo => '複製到…';

  @override
  String get macMoveToTrash => '移到垃圾桶';

  @override
  String get macDeselectAll => '取消全選';

  @override
  String get macToggleSidebar => '顯示或隱藏側邊欄';

  @override
  String get macEnclosingFolder => '上層資料夾';

  @override
  String get macRedo => '重做';

  @override
  String get macCut => '剪下';

  @override
  String get macPaste => '貼上';

  @override
  String get macMenuHelp => '輔助說明';

  @override
  String get macShortcutsTitle => '鍵盤快速鍵';

  @override
  String get macHelpSelecting => '選取';

  @override
  String get macHelpFiles => '檔案和資料夾';

  @override
  String get macHelpWindow => '視窗';

  @override
  String get macHelpSelectOne => '選取一個項目';

  @override
  String get macHelpSelectRange => '選取連續項目';

  @override
  String get macHelpSelectMore => '加入或移除一個項目';

  @override
  String get macHelpSelectBox => '框選';

  @override
  String get macHelpMoveSelection => '移動選取項目';

  @override
  String get macHelpExtendSelection => '延伸選取範圍';

  @override
  String get macHelpMoreActions => '更多動作';

  @override
  String get macHelpClick => '按一下';

  @override
  String get macHelpDoubleClick => '按兩下';

  @override
  String get macHelpShiftClick => '按住 Shift 並按一下';

  @override
  String get macHelpCommandClick => '按住 Command 並按一下';

  @override
  String get macHelpRightClick => '按右鍵';

  @override
  String get macHelpDrag => '從空白處拖移';

  @override
  String get macFilterFolders => '篩選資料夾';

  @override
  String macAddingFiles(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
    );
    return '正在加入 $_temp0 · $percent%';
  }

  @override
  String get detailsBackup => '備份';

  @override
  String get backupOnTelegram => '已在 Telegram';

  @override
  String get backupWaiting => '等待上傳';

  @override
  String backupLocalOnly(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac',
        'pc': '電腦',
        'other': '手機',
      },
    );
    return '僅在這台$_temp0上';
  }

  @override
  String get macCompressing => '正在壓縮…';

  @override
  String get macDeletingRemote => '正在從 Telegram 刪除…';

  @override
  String get macDeleteWaiting => '等待從 Telegram 刪除';

  @override
  String get macDeleteKept => '已刪除的檔案仍保留在 Telegram 上，因為另一部裝置變更了此保險庫';

  @override
  String get trashDeleteRemoteNote => 'Telegram 上的加密副本也會被刪除，復原短語無法將其找回。';

  @override
  String get macSyncOff => '同步已關閉';

  @override
  String macSyncProgress(int done, int total) {
    return '正在同步 $done/$total';
  }

  @override
  String macUndoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': '復原移動',
        'copy': '復原複製',
        'rename': '復原重新命名',
        'trash': '復原移到垃圾桶',
        'newFolder': '復原新增資料夾',
        'other': '復原',
      },
    );
    return '$_temp0';
  }

  @override
  String macRedoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': '重做移動',
        'copy': '重做複製',
        'rename': '重做重新命名',
        'trash': '重做移到垃圾桶',
        'newFolder': '重做新增資料夾',
        'other': '重做',
      },
    );
    return '$_temp0';
  }

  @override
  String get macUndone => '已復原。';

  @override
  String get macRedone => '已重做。';

  @override
  String get macUndoFailed => '操作失敗，未做任何變更。';

  @override
  String get macDuplicate => '製作副本';

  @override
  String macDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已為 $count 個項目製作副本。',
    );
    return '$_temp0';
  }

  @override
  String get macMoveHere => '移動到這裡';

  @override
  String get macNothingToPaste => '請先在 Orbit 或 Finder 中複製檔案，然後貼上。';

  @override
  String get macHelpDragMove => '拖到資料夾上';

  @override
  String get macHelpDragCopy => 'Option + 拖曳';

  @override
  String get errorPlacesChanged => '這些項目之後已有變動，因此未做任何變更。';

  @override
  String get errorFolderNotEmpty => '此資料夾中現在有項目，因此已保留。';

  @override
  String clashTitle(String name) {
    return '「$name」已存在';
  }

  @override
  String clashBody(String folder) {
    return '$folder 中已有同名項目。';
  }

  @override
  String get clashReplaceNote => '取代會將現有項目移到垃圾桶。';

  @override
  String get clashMergeNote => '合併會將所有內容放入一個資料夾，同名檔案都會保留。';

  @override
  String get clashKeepBoth => '保留兩者';

  @override
  String get clashReplace => '取代';

  @override
  String get clashMerge => '合併';

  @override
  String get clashSkip => '略過';

  @override
  String clashApplyAll(int count) {
    return '套用到全部（剩餘 $count 個）';
  }

  @override
  String get errorNameTaken => '此資料夾中已使用該名稱。';

  @override
  String get renameExtensionTitle => '更改副檔名？';

  @override
  String renameExtensionBody(String name) {
    return '檔案將命名為「$name」，可能無法再開啟。';
  }

  @override
  String get renameExtensionKeep => '保留副檔名';

  @override
  String get renameExtensionChange => '更改';

  @override
  String macRenameTitle(int count) {
    return '重新命名 $count 個項目';
  }

  @override
  String get macRenameReplaceMode => '取代文字';

  @override
  String get macRenameAddMode => '加入文字';

  @override
  String get macRenameNumberMode => '編號';

  @override
  String get macRenameFind => '尋找';

  @override
  String get macRenameWith => '取代為';

  @override
  String get macRenameBefore => '名稱之前';

  @override
  String get macRenameAfter => '名稱之後';

  @override
  String get macRenameBase => '名稱';

  @override
  String get macRenameProblem => '有些名稱為空或已被使用。';

  @override
  String get trashSearchHint => '搜尋垃圾桶';

  @override
  String get trashFolderEmpty => '此資料夾是空的。';

  @override
  String trashTotalSize(String size) {
    return '總大小：$size。';
  }

  @override
  String get trashRestoreAskTitle => '要還原到哪裡？';

  @override
  String get trashRestoreInTrash => '原資料夾也在垃圾桶中。';

  @override
  String get trashRestoreGone => '原資料夾已不存在。';

  @override
  String get trashRestoreFolderToo => '一併還原資料夾';

  @override
  String get trashRestoreChoose => '選擇資料夾…';

  @override
  String get trashRestoreTo => '還原到';

  @override
  String get trashDateDeleted => '刪除日期';

  @override
  String get macImportPreparing => '正在準備匯入…';

  @override
  String macImportProgress(int done, int total) {
    return '正在匯入 $done/$total';
  }

  @override
  String macImportPaused(int done, int total) {
    return '匯入已暫停 · $done/$total';
  }

  @override
  String get macImportCancel => '取消匯入';

  @override
  String get macImportTitle => '匯入這些檔案？';

  @override
  String macImportTooLarge(int count) {
    return '超過 4 GB 限制，將不匯入：$count';
  }

  @override
  String macImportDuplicates(int count) {
    return '略過保險庫中已有的檔案（$count）';
  }

  @override
  String macImportNoSpace(String needed, String free) {
    return '可用空間不足。需要 $needed，僅剩 $free。';
  }

  @override
  String get macImportNothing => '這裡沒有可匯入的內容。';

  @override
  String macImportDone(int count) {
    return '已加入檔案：$count';
  }

  @override
  String macImportStopped(int count) {
    return '匯入已停止。已加入檔案：$count';
  }

  @override
  String get macImportFailedTitle => '有些檔案未匯入';

  @override
  String get macImportLink => '不匯入連結。';

  @override
  String get macImportChoose => '選擇要匯入的檔案或資料夾。原件會保持不動。';

  @override
  String get errorDiskFull => '可用空間不足。';

  @override
  String get macExport => '匯出';

  @override
  String get macExportMessage => '選擇儲存位置。匯出的檔案未加密。';

  @override
  String macExporting(int done, int total) {
    return '正在匯出 $done/$total';
  }

  @override
  String macExportDone(int count) {
    return '已匯出檔案：$count';
  }

  @override
  String macExportStopped(int count) {
    return '匯出已停止。已匯出檔案：$count';
  }

  @override
  String get macExportFailedTitle => '有些檔案未匯出';

  @override
  String get clashOverwriteNote => '取代會覆寫現有檔案，且無法復原。';

  @override
  String get transfersClearCompleted => '清除已完成的傳輸';

  @override
  String get transfersClearFailed => '無法清除清單。';
}
