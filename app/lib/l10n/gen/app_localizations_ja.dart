import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get actionRetry => '再試行';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionBack => '戻る';

  @override
  String get actionDelete => '削除';

  @override
  String get actionRestore => '復元';

  @override
  String get actionView => '表示';

  @override
  String get actionUndo => '元に戻す';

  @override
  String get actionCreate => '作成';

  @override
  String get actionRename => '名前を変更';

  @override
  String get actionDetails => '詳細';

  @override
  String get actionUpdate => '更新';

  @override
  String get actionTryAgain => 'もう一度試す';

  @override
  String get actionOk => 'OK';

  @override
  String get actionStartOver => '最初からやり直す';

  @override
  String get actionClose => '閉じる';

  @override
  String get commonFolder => 'フォルダ';

  @override
  String get commonFile => 'ファイル';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のファイル',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のフォルダ',
    );
    return '$_temp0';
  }

  @override
  String get bootstrapOpeningSemantics => '保管庫を開いています';

  @override
  String get bootstrapUnlocking => '保管庫のロックを解除しています';

  @override
  String get storageOpenFailureTitle => 'Orbit はアプリのストレージを開けませんでした';

  @override
  String get storageOpenFailureBody => '空き容量を少し増やすかアプリを再起動して、もう一度お試しください。';

  @override
  String get shareAddFailed => 'そのファイルを追加できませんでした。';

  @override
  String get addedToTransfers => '転送に追加しました';

  @override
  String get bootstrapFailureTitle => 'Orbit は保管庫を開けませんでした';

  @override
  String get bootstrapRetrySemantics => '保管庫をもう一度開く';

  @override
  String get bootstrapStartOverSemantics => '最初からやり直し、この端末のアクセス権を削除';

  @override
  String get bootstrapStartOverRemoveSemantics => 'この端末のアクセス権を削除して最初からやり直す';

  @override
  String get startOverTitle => '最初からやり直しますか？';

  @override
  String get startOverDetailNoSession => 'この端末に保存された鍵と Telegram のセッションデータを削除します。フレーズで復元するかアプリのストレージを消去するまで、保管庫のファイルは残ります。';

  @override
  String get startOverDetailWithSession => 'この端末にある保管庫のローカルデータ、保存された鍵、Telegram のセッションデータを削除します。後からリカバリーフレーズで復元できます。';

  @override
  String get bootstrapFailureKeyRead => '保存された保管庫の鍵を読み取れませんでした。';

  @override
  String get bootstrapFailureVaultRead => '保管庫のファイルを読み取れませんでした。もう一度お試しください。';

  @override
  String get bootstrapFailureTelegramNotReady => 'Telegram の準備ができていません。もう一度お試しください。';

  @override
  String get bootstrapFailureGeneric => '保管庫を開くときに問題が発生しました。';

  @override
  String get bootstrapFailureVaultFolderMissing => 'ローカルの保管庫フォルダが見つかりませんでした。';

  @override
  String get bootstrapFailureResetFailed => 'ローカルの保管庫をリセットできませんでした。';

  @override
  String get bootstrapFailureVaultNotFoundTelegram => 'このフレーズのバックアップが Telegram チャンネルに見つかりませんでした。フレーズと Telegram アカウントを確認し、「再試行」をタップしてください。「最初からやり直す」を選ぶと新しい保管庫が作成されます。';

  @override
  String get bootstrapFailureVaultNotFoundLocal => 'このフレーズの保管庫データはこの端末に見つかりませんでした。Telegram にバックアップしていた場合は、「最初からやり直す」を選び、先に Telegram に接続してから復元してください。';

  @override
  String get tabLibrary => 'ライブラリ';

  @override
  String get tabRecent => '最近';

  @override
  String get tabSettings => '設定';

  @override
  String updateBannerTitle(String version) {
    return 'Orbit $version を利用できます';
  }

  @override
  String get updateBannerDismissTooltip => '更新の通知を閉じる';

  @override
  String get transfersPillHint => '転送を開きます';

  @override
  String transfersPillLabel(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のファイル',
    );
    return '$_temp0をアップロード中 · $percent%';
  }

  @override
  String get settingsAppearanceSection => '外観';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String themeFollowingPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0の設定に従っています。変更するにはライトかダークを選んでください。';
  }

  @override
  String get themeDarkOn => 'Orbit はダークカラーで表示されています。';

  @override
  String get themeLightOn => 'Orbit はライトカラーで表示されています。';

  @override
  String get themeSaveFailed => '外観を保存できませんでした。';

  @override
  String get settingsDynamicColorTitle => 'ダイナミックカラー';

  @override
  String get settingsDynamicColorSubtitle => 'Android 12 以降で壁紙の色に合わせます。';

  @override
  String get settingsDynamicColorSemantics => '壁紙に合わせたダイナミックカラー';

  @override
  String get settingsLanguageSection => '言語';

  @override
  String get languageSystem => 'システム';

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
  String get languageSaveFailed => '言語を保存できませんでした。';

  @override
  String get settingsSecuritySection => 'セキュリティ';

  @override
  String get recoveryPhraseTitle => 'リカバリーフレーズ';

  @override
  String get settingsRecoveryPhraseSubtitle => 'この保管庫を復元する 24 個の単語を表示またはコピーします。';

  @override
  String get settingsLocalIndexTitle => 'ローカルインデックス';

  @override
  String settingsLocalIndexSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '名前、サイズ、フォルダは、この$_temp0の暗号化された SQLCipher データベースに保存されます。ファイルの中身は封印されたままです。';
  }

  @override
  String get settingsBackupSection => 'バックアップ';

  @override
  String get settingsBackupWifiTitle => 'Wi-Fi のみ';

  @override
  String get settingsBackupWifiSubtitle => 'Wi-Fi 接続中のみアップロードします。';

  @override
  String get settingsBackupWifiSemantics => 'Wi-Fi でのみアップロード';

  @override
  String get settingsBackupChargingTitle => '充電中のみ';

  @override
  String get settingsBackupChargingSubtitle => '充電中のみアップロードします。';

  @override
  String get settingsBackupChargingSemantics => '充電中のみアップロード';

  @override
  String get settingsBackupCameraTitle => 'カメラフォルダ';

  @override
  String get settingsBackupCameraNotSet => '未設定';

  @override
  String get settingsBackupCameraRemove => '解除';

  @override
  String get settingsTelegramBackupTitle => 'Telegram にバックアップ';

  @override
  String get settingsTelegramBackupSubtitle => '暗号化したファイルを自分専用の非公開チャンネルに保存します。リカバリーフレーズは変わりません。';

  @override
  String get settingsTelegramConnectedTitle => 'Telegram バックアップに接続済み';

  @override
  String get settingsTelegramConnectedSubtitle => '暗号化したファイルは自分専用の非公開 Telegram チャンネルに保存されています。';

  @override
  String get settingsTelegramConfirmTitle => 'Telegram にバックアップしますか？';

  @override
  String get settingsTelegramConfirmBody => '電話番号でサインインします。Orbit は非公開チャンネルを作成し、暗号化したファイルをアップロードします。リカバリーフレーズはそのまま使えます。';

  @override
  String get settingsTelegramConfirmAction => '続ける';

  @override
  String get settingsTelegramProgressTitle => 'Telegram にバックアップ中';

  @override
  String get settingsTelegramProgressBody => '暗号化したファイルのアップロード中は、アプリを開いたままにしてください。';

  @override
  String get settingsTelegramProgressPreparing => 'バックアップを準備しています...';

  @override
  String settingsTelegramProgressCount(int done, int total) {
    return '暗号化パート $done / $total';
  }

  @override
  String settingsTelegramMigrateFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'Telegram にバックアップできませんでした。保管庫はこの$_temp0に残っています。接続を確認して、もう一度お試しください。';
  }

  @override
  String get settingsDataSection => 'データ';

  @override
  String get settingsTrashTitle => 'ゴミ箱';

  @override
  String get settingsTrashSubtitle => '項目を復元するか、完全に削除します。';

  @override
  String get transfersTitle => '転送';

  @override
  String get settingsTransfersSubtitle => 'アップロードの確認、一時停止、キャンセル、完了したファイルの確認ができます。';

  @override
  String get settingsExportTitle => '復号して書き出す';

  @override
  String get settingsExportSubtitleProgress => '選択したフォルダにファイルを書き込んでいます...';

  @override
  String get settingsExportSubtitle => 'すべてのファイルを、選んだフォルダに暗号化なしで書き出します。';

  @override
  String get settingsVaultSection => '保管庫';

  @override
  String get settingsHealthTitle => '状態チェック';

  @override
  String get settingsHealthSubtitle => '保存されたパートを今も復号できるか確認します。';

  @override
  String get settingsAboutSection => 'このアプリについて';

  @override
  String get settingsUpdatesTitle => 'アプリの更新';

  @override
  String get settingsWhereFilesTitle => 'ファイルの保存場所';

  @override
  String settingsWhereFilesSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'ローカルの保管庫はこの$_temp0に残ります。初期設定時または「設定」で Telegram に接続すると、暗号化したファイルを自分のチャンネルに保存できます。';
  }

  @override
  String get settingsDesignGalleryTitle => 'デザインギャラリー';

  @override
  String get settingsDesignGallerySubtitle => '色、書体、ボタン、チップ、タイル、状態。';

  @override
  String get settingsSourceCodeTitle => 'ソースコード';

  @override
  String get settingsMitTitle => 'MIT ライセンス';

  @override
  String get settingsMitSubtitle => 'Orbit は MIT ライセンスで公開されています。全文はソースリポジトリに含まれています。';

  @override
  String get settingsTelegramApiTitle => 'Telegram API';

  @override
  String get settingsTelegramApiSubtitle => 'Telegram へのサインインには Telegram API を使用します。Orbit は Telegram と提携しておらず、承認も受けていません。';

  @override
  String get settingsSourceCopied => 'ソースコードのリンクをコピーしました。';

  @override
  String get folderPickerFailed => 'フォルダの選択画面を開けませんでした。';

  @override
  String exportFailedCount(int exported, String path) {
    return '$exported 個のファイルを $path に書き出しました。';
  }

  @override
  String exportFailedPartial(int exported, int failed) {
    return '$exported 個のファイルを書き出しました。$failed 個は書き込めませんでした。';
  }

  @override
  String get exportVaultFailed => '保管庫を書き出せませんでした。';

  @override
  String get cameraFolderSaveFailed => 'カメラフォルダを保存できませんでした。';

  @override
  String get updateStatusCheck => '更新を確認';

  @override
  String get updateStatusChecking => '確認しています...';

  @override
  String get updateStatusUpToDate => '最新バージョンです';

  @override
  String get updateStatusAvailableGeneric => '更新があります';

  @override
  String updateStatusAvailableVersion(String version) {
    return '$version に更新できます';
  }

  @override
  String get updateStatusDownloading => '更新をダウンロードしています...';

  @override
  String get updateStatusDownloaded => '更新をダウンロードしました';

  @override
  String get updateStatusAwaitingPermission => '続けるにはアプリのインストールを許可してください';

  @override
  String get updateStatusInstalling => 'インストーラーを開いています...';

  @override
  String get updateStatusError => '更新を確認できませんでした。タップして再試行してください。';

  @override
  String get updateSheetTitle => 'Orbit を更新';

  @override
  String get updateWhatsNew => '新機能';

  @override
  String get updateHighlightsFallback => '不具合の修正とパフォーマンスの改善。';

  @override
  String updateVersionOnly(String version) {
    return 'バージョン $version';
  }

  @override
  String updateVersionFrom(String current, String version) {
    return 'バージョン $current → $version';
  }

  @override
  String get updateChecking => '更新を確認しています...';

  @override
  String get updateUpToDate => '最新バージョンです。';

  @override
  String get updateCheckFailed => '更新を確認できませんでした。';

  @override
  String get updateCheckPrompt => 'Orbit の最新リリースを確認します。';

  @override
  String get updateReadyToInstall => '更新をインストールする準備ができました。';

  @override
  String get updateInstall => 'インストール';

  @override
  String get updatePermissionMessage => '次の画面で Orbit によるアプリのインストールを許可し、ここに戻ってください。インストールは自動的に続きます。';

  @override
  String get updatePermissionSettings => '権限の設定を開く';

  @override
  String get updateInstalling => 'システムのインストーラーを開いています...';

  @override
  String get updateErrorFallback => 'Orbit を更新できませんでした。';

  @override
  String updateDownloading(String received) {
    return 'ダウンロード中... $received';
  }

  @override
  String updateDownloadProgress(int percent, String received, String total) {
    return '$percent% · $received / $total';
  }

  @override
  String get recoveryNoKey => 'この端末には保管庫の鍵が保存されていません。';

  @override
  String get recoveryReadFailed => '保管庫の鍵を読み取れませんでした。もう一度お試しください。';

  @override
  String get recoveryReading => '読み取り中...';

  @override
  String get recoveryConfirmReason => 'リカバリーフレーズを表示';

  @override
  String get recoveryNotConfirmed => '本人確認ができなかったため、フレーズは非表示のままです。';

  @override
  String get recoveryShowButton => 'リカバリーフレーズを表示';

  @override
  String recoveryNeedWords(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'デバイス',
        'pc': 'デバイス',
        'other': '端末',
      },
    );
    return '別の$_temp0で保管庫を開くには、これらの単語が必要です。Orbit では再設定できません。';
  }

  @override
  String get recoveryCopied => 'リカバリーフレーズをコピーしました';

  @override
  String get recoveryCopy => 'リカバリーフレーズをコピー';

  @override
  String get recoveryHide => 'リカバリーフレーズを隠す';

  @override
  String get recoveryWarning => 'この 24 個の単語を知っている人は誰でも保管庫を読めます。秘密にし、決して共有しないでください。';

  @override
  String get onboardingCreateFailed => '保管庫を作成できませんでした。もう一度お試しください。';

  @override
  String get vaultLocationMessage => '暗号化した保管庫のファイルを保存する場所を選んでください。';

  @override
  String get vaultLocationChoose => 'このフォルダを使用';

  @override
  String get onboardingPhraseReadFailed => 'そのフレーズを読み取れませんでした。もう一度お試しください。';

  @override
  String get onboardingSaveKeyFailed => '保管庫の鍵を保存できませんでした。もう一度お試しください。';

  @override
  String get restoreErrorWrongWordCount => 'リカバリーフレーズは 24 個の単語です。数を確認して、もう一度お試しください。';

  @override
  String get restoreErrorUnknownWord => 'リカバリー用の単語リストにない単語が含まれています。';

  @override
  String get restoreErrorBadChecksum => 'これらの単語は有効なリカバリーフレーズになりません。';

  @override
  String get welcomeTagline => '自分の Telegram アカウントにファイルを非公開で保存。すべて暗号化されたままです。';

  @override
  String get welcomeNoAccount => 'Orbit のアカウントは不要。Orbit のサーバーもありません。';

  @override
  String get welcomeCreateVault => '保管庫を作成';

  @override
  String get welcomeCreatingVault => '保管庫を作成しています...';

  @override
  String get welcomeRestoreVault => '保管庫を復元';

  @override
  String get welcomeTelegramSignIn => 'Telegram でサインイン';

  @override
  String get restoreBackTooltip => 'ようこそ画面に戻る';

  @override
  String get restoreTitle => '保管庫を復元';

  @override
  String get restoreSubtitle => 'この保管庫の作成時に保存した、24 個の単語のリカバリーフレーズを入力してください。';

  @override
  String get restorePhraseHelper => '24 個の単語をスペースで区切ってください。';

  @override
  String get restoringVault => '保管庫を復元しています...';

  @override
  String get restoreTelegramConnectedDetail => 'Telegram アカウントに接続しました。復元すると保管庫が開きます。';

  @override
  String get restoreTelegramConnectDetail => 'Telegram チャンネルに保存していますか？先に同じアカウントに接続してから、フレーズを入力してください。';

  @override
  String get restoreTelegramConnected => 'Telegram に接続済み';

  @override
  String get restoreTelegramConnect => 'Telegram アカウントに接続';

  @override
  String get telegramConfirmTitle => '接続しました';

  @override
  String get telegramCreateVault => '新しい保管庫を作成';

  @override
  String get telegramCreatingVault => '保管庫を作成しています...';

  @override
  String get telegramCreateVaultHelper => '新しく始めます。';

  @override
  String get telegramRestoreExisting => '既存の保管庫を復元';

  @override
  String get telegramRestoreExistingHelper => '24 個の単語のリカバリーフレーズを使います。';

  @override
  String get telegramFilledFromClipboard => 'クリップボードから入力しました。';

  @override
  String get telegramBrowserFailed => 'ブラウザを開けませんでした。my.telegram.org/apps にアクセスしてください';

  @override
  String get telegramCouldNotContinue => 'Telegram に接続できませんでした。もう一度お試しください。';

  @override
  String get telegramEnterApiId => '有効な API ID を入力してください。';

  @override
  String get telegramEnterApiHash => 'API hash を入力してください。';

  @override
  String get telegramMissingCredentials => 'サインインを開始できませんでした。もう一度お試しください。';

  @override
  String get telegramSaveCredentialsFailed => 'Telegram のサインイン情報を保存できませんでした。もう一度お試しください。';

  @override
  String get telegramEnterPhone => '電話番号を入力してください。';

  @override
  String get telegramEnterCode => 'Telegram から届いたコードを入力してください。';

  @override
  String get telegramCodeResent => 'コードを再送しました。Telegram を確認してください。';

  @override
  String get telegramEnterPassword => 'パスワードを入力してください。';

  @override
  String get telegramOtherDeviceTitle => '別の方法でサインイン';

  @override
  String get telegramOtherDeviceMessage => 'QR コードでのサインインにはまだ対応していません。戻って、電話番号のコードでサインインしてください。';

  @override
  String get telegramRegistrationTitle => '登録が必要です';

  @override
  String get telegramRegistrationMessage => 'Telegram からこの番号の登録を求められました。このバージョンでは登録を完了できません。戻って別の番号をお試しください。';

  @override
  String get telegramFinishingSignIn => 'サインインを完了しています...';

  @override
  String get telegramSignInEndedTitle => 'Telegram のサインインが終了しました';

  @override
  String get telegramSignInEndedMessage => 'このサインインは終了しました。戻ってもう一度お試しください。';

  @override
  String get telegramConnecting => 'Telegram に接続しています...';

  @override
  String get telegramCredentialsSubtitle => '続けるには、自分の Telegram アプリの情報を入力してください。';

  @override
  String get telegramLegalDisclosure => 'Orbit は Telegram と提携していません。';

  @override
  String get telegramOpenApiPage => 'my.telegram.org を開く';

  @override
  String get telegramApiSteps => '1. ブラウザでサインインします。\n2. API development tools を開き、アプリを作成します。\n3. API ID、続けて API hash をコピーします。戻ると Orbit が自動で入力します。';

  @override
  String get telegramApiIdLabel => 'API ID';

  @override
  String get telegramApiHashLabel => 'API Hash';

  @override
  String get telegramApiFreeNote => 'my.telegram.org で自分のアプリ用に無料で取得できます';

  @override
  String get telegramContinue => '続ける';

  @override
  String get telegramPhoneTitle => '電話番号を入力';

  @override
  String get telegramPhoneSubtitle => 'Telegram がこの番号にコードを送信します。';

  @override
  String get telegramPhoneLabel => '電話番号';

  @override
  String get telegramCountryCode => '国番号';

  @override
  String get telegramCountrySearch => '国名または国番号を検索';

  @override
  String get telegramSendCode => 'コードを送信';

  @override
  String get telegramCodeTitle => 'コードを入力';

  @override
  String get telegramCodeSubtitle => 'Telegram から届いたコードを入力してください。';

  @override
  String get telegramCodeLabel => 'コード';

  @override
  String get telegramResendCode => 'コードを再送';

  @override
  String get telegramVerifyCode => 'コードを確認';

  @override
  String get telegramPasswordTitle => 'パスワードを入力';

  @override
  String get telegramPasswordSubtitle => 'このアカウントには 2 段階認証のパスワードが設定されています。';

  @override
  String telegramPasswordHint(String hint) {
    return 'ヒント: $hint';
  }

  @override
  String get telegramPasswordLabel => 'パスワード';

  @override
  String get telegramSignInButton => 'サインイン';

  @override
  String get telegramConnectingButton => '接続中...';

  @override
  String get libraryImportTooltip => 'ファイルを読み込む';

  @override
  String get libraryImport => '読み込む';

  @override
  String get libraryLoadMoreFailed => '続きを読み込めませんでした。タップして再試行してください。';

  @override
  String get libraryOptionsTooltip => 'ライブラリのオプション';

  @override
  String get libraryNewFolder => '新規フォルダ';

  @override
  String get libraryRewindThisFolder => 'このフォルダを巻き戻す';

  @override
  String get librarySearchTooltip => '検索';

  @override
  String get librarySearchPlaceholder => 'ファイルを検索';

  @override
  String libraryEncryptedOnPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0で暗号化済み';
  }

  @override
  String libraryEncryptedSemantics(String device, String files, String folders) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0で暗号化済み、$files、$folders。状態チェックを開きます。';
  }

  @override
  String libraryCategorySemantics(String label, String count, String page) {
    return '$label、$count。$pageページを開きます。';
  }

  @override
  String get homeCategoriesTitle => 'カテゴリ';

  @override
  String get homeViewAll => 'すべて表示';

  @override
  String get homeCategoryApps => 'アプリ';

  @override
  String get homeCollectionsTitle => 'コレクション';

  @override
  String get homeSafeFolder => 'セーフフォルダ';

  @override
  String get homeSafeFolderSoon => 'セーフフォルダは近日公開予定です';

  @override
  String get libraryShowListTooltip => 'リスト表示';

  @override
  String get libraryShowGridTooltip => 'グリッド表示';

  @override
  String get libraryVaultOpenFailed => '保存された保管庫を開けませんでした。';

  @override
  String get libraryLoadFailed => 'ライブラリを読み込めませんでした。';

  @override
  String get libraryEmptyTitle => 'まだ何もありません';

  @override
  String libraryEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '「読み込む」をタップしてファイルを追加します。保存前にこの$_temp0で暗号化されるため、フォルダの内容はこの$_temp1だけのものです。';
  }

  @override
  String libraryMoreActionsTooltip(String name) {
    return '$name のその他の操作';
  }

  @override
  String get librarySaveCopy => 'コピーを保存';

  @override
  String get libraryRenameNameLabel => '名前';

  @override
  String get libraryRenamed => '名前を変更しました。';

  @override
  String get libraryRenameFailed => 'その項目の名前を変更できませんでした。';

  @override
  String get librarySaveCopyDialogTitle => 'コピーの保存先';

  @override
  String librarySaved(String name) {
    return '$name を保存しました。';
  }

  @override
  String get librarySaveFailed => 'そのファイルを保存できませんでした。';

  @override
  String get libraryFilePickerFailed => 'ファイルの選択画面を開けませんでした。';

  @override
  String get libraryCouldNotReadFile => 'そのファイルを読み取れませんでした。';

  @override
  String libraryAddedFiles(int added) {
    return '$added 個のファイルを転送に追加しました';
  }

  @override
  String libraryAddedSomeFiles(int added, int total) {
    return '$total 個中 $added 個のファイルを転送に追加しました';
  }

  @override
  String get libraryFolderNameLabel => 'フォルダ名';

  @override
  String get libraryFolderCreated => 'フォルダを作成しました。';

  @override
  String get libraryFolderCreateFailed => 'フォルダを作成できませんでした。';

  @override
  String get movedToTrash => 'ゴミ箱に移動しました。';

  @override
  String get libraryDeleteFailed => 'その項目を削除できませんでした。';

  @override
  String libraryRestored(String name) {
    return '$name を復元しました。';
  }

  @override
  String get libraryRestoreFailed => 'その項目を復元できませんでした。';

  @override
  String get detailsType => '種類';

  @override
  String get detailsSize => 'サイズ';

  @override
  String get detailsLocation => '場所';

  @override
  String get detailsModified => '更新日';

  @override
  String get detailsStored => '保存';

  @override
  String get detailsEncryptedBeforeStorage => '保存前に暗号化済み';

  @override
  String detailsFileType(String type) {
    return '$type ファイル';
  }

  @override
  String get categoryLoadFailedTitle => 'ファイルを読み込めませんでした';

  @override
  String categoryLoadFailedBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0のライブラリを読み取れませんでした。もう一度お試しください。';
  }

  @override
  String get categoryBackToLibrary => 'ライブラリに戻る';

  @override
  String get categoryEmptyBody => 'すべてのフォルダにあるこのカテゴリのファイルが、新しい順にここに表示されます。';

  @override
  String get categoryEmptyImages => '画像はまだありません';

  @override
  String get categoryEmptyVideos => '動画はまだありません';

  @override
  String get categoryEmptyAudio => 'オーディオはまだありません';

  @override
  String get categoryEmptyDocuments => '書類はまだありません';

  @override
  String get categoryEmptyOther => 'その他のファイルはまだありません';

  @override
  String get categoryEmptyAll => 'ファイルはまだありません';

  @override
  String get categoryToday => '今日';

  @override
  String get categoryYesterday => '昨日';

  @override
  String get recentEarlier => 'それ以前';

  @override
  String daysAgo(int days) {
    return '$days 日前';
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
  String get weekdayMonShort => '月';

  @override
  String get weekdayTueShort => '火';

  @override
  String get weekdayWedShort => '水';

  @override
  String get weekdayThuShort => '木';

  @override
  String get weekdayFriShort => '金';

  @override
  String get weekdaySatShort => '土';

  @override
  String get weekdaySunShort => '日';

  @override
  String get recentLoadFailed => '最近のファイルを読み込めませんでした。';

  @override
  String get recentEmptyTitle => '最近のファイルはありません';

  @override
  String get recentEmptyBody => '読み込んだファイルは、フォルダに関係なく新しい順にここに表示されます。';

  @override
  String get recentBrowseLibrary => 'ライブラリを見る';

  @override
  String get searchHint => '名前を検索';

  @override
  String get searchClearTooltip => '検索をクリア';

  @override
  String get searchEmptyTitle => '保管庫を検索';

  @override
  String searchEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '名前を入力して検索します。検索処理はこの$_temp0内だけで行われます。';
  }

  @override
  String get searchRecent => '最近の検索';

  @override
  String get searchSuggestionsTitle => 'お探しの項目かもしれません';

  @override
  String get searchFiltersTitle => 'フィルタ';

  @override
  String get searchByNameOnly => '名前のみで検索';

  @override
  String get utilitiesTitle => 'ユーティリティ';

  @override
  String get searchFailedTitle => '検索できませんでした。';

  @override
  String get searchFailedBody => 'しばらくしてからもう一度お試しください。';

  @override
  String get searchNoMatchesTitle => '一致する項目はありません。';

  @override
  String get searchNoMatchesBody => 'もっと短い語か、別の名前をお試しください。';

  @override
  String get trashLoadFailed => 'ゴミ箱を読み込めませんでした。';

  @override
  String get trashEmptyTitle => 'ゴミ箱は空です。';

  @override
  String get trashEmptyBody => '削除したファイルは、復元するか完全に削除するまでここに残ります。';

  @override
  String get trashPurge => '完全に削除';

  @override
  String get trashDeleteConfirmTitle => '完全に削除しますか？';

  @override
  String get deleteConfirmTitle => 'ゴミ箱に移動しますか？';

  @override
  String get deleteConfirmAction => 'ゴミ箱に移動';

  @override
  String deleteConfirmSingleBody(String name) {
    return '$name をゴミ箱に移動します。後から復元できます。';
  }

  @override
  String deleteConfirmManyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件をゴミ箱に移動します。後から復元できます。',
    );
    return '$_temp0';
  }

  @override
  String get exportConfirmTitle => '復号したファイルを書き出しますか？';

  @override
  String get exportConfirmBody => 'すべてのファイルが、選んだフォルダに暗号化なしで書き込まれます。復号されたコピーは、削除するまで保管庫の外に残ります。';

  @override
  String get exportConfirmAction => 'フォルダを選択';

  @override
  String get cameraFolderRemoveConfirmTitle => 'カメラフォルダを解除しますか？';

  @override
  String cameraFolderRemoveConfirmBody(String path) {
    return '$path の自動読み込みを停止します。';
  }

  @override
  String get cancelUploadConfirmTitle => 'アップロードをキャンセルしますか？';

  @override
  String cancelUploadConfirmBody(String name) {
    return '$name のアップロードを停止し、未完了の転送データを破棄します。';
  }

  @override
  String trashDeleteConfirmBody(String name) {
    return '$name とその中身をすべて削除します。この操作は取り消せません。';
  }

  @override
  String trashDeleted(String name) {
    return '$name を削除しました。';
  }

  @override
  String get trashPurgeFailed => 'その項目を完全に削除できませんでした。';

  @override
  String get rewindTitle => '巻き戻し';

  @override
  String get rewindLoadFailed => '履歴を読み込めませんでした。';

  @override
  String get rewindEmptyTitle => '履歴はまだありません。';

  @override
  String get rewindEmptyBody => 'このフォルダに変更を加えると、ここに表示されます。';

  @override
  String get rewindNothingAtTime => 'この時点では、このフォルダに何もありません。';

  @override
  String get rewindRestoreName => '名前を戻す';

  @override
  String get rewindDeleted => '削除済み';

  @override
  String rewindRenamedTo(String name) {
    return '名前を $name に変更しました。';
  }

  @override
  String get rewindRenameFailed => 'その項目の名前を変更できませんでした。';

  @override
  String get healthRepairNone => '修復できるパートがありませんでした。パリティが欠落または破損している可能性があります。';

  @override
  String get healthRepairedOne => 'パリティから 1 個のパートを修復しました。';

  @override
  String healthRepairedMany(int count) {
    return 'パリティから $count 個のパートを修復しました。';
  }

  @override
  String get healthRepairFailed => '修復を完了できませんでした。もう一度お試しください。';

  @override
  String get healthUnknownFile => '不明なファイル';

  @override
  String get healthScanningButton => 'スキャン中...';

  @override
  String get healthScanAgain => 'もう一度スキャン';

  @override
  String get healthPartsChecked => '確認済みのパート';

  @override
  String get healthMissing => '欠落';

  @override
  String get healthUnreadable => '読み取り不可';

  @override
  String get healthMissingStatus => '欠落';

  @override
  String get healthUnreadableStatus => '読み取り不可';

  @override
  String get healthIssuesSection => '問題';

  @override
  String get healthParityInfo => 'Orbit は、複数のパートからなるファイルのパリティを保存します。修復では、残ったパートとパリティから欠けたパートを再構築します。パリティがない場合や失われたパートが多すぎる場合は、その旨を表示し、何も変更しません。';

  @override
  String get healthRepairing => '修復中...';

  @override
  String get healthRepairButton => '欠落したパートを修復';

  @override
  String get healthStatusFailed => 'スキャンを完了できませんでした。もう一度お試しください。';

  @override
  String get healthStatusChecking => '保存されたパートを確認しています...';

  @override
  String get healthStatusNotChecked => 'まだ確認していません。';

  @override
  String get healthStatusNothingToCheck => '確認する項目はまだありません。';

  @override
  String get healthStatusAllIntact => '確認したパートはすべて正常です。';

  @override
  String get healthStatusOneNeedsAttention => '1 個のパートに注意が必要です。';

  @override
  String healthStatusManyNeedAttention(int count) {
    return '$count 個のパートに注意が必要です。';
  }

  @override
  String get healthLastCheckedReading => '端末内の暗号化データのみを読み取っています。';

  @override
  String get healthLastCheckedImportThenScan => 'ファイルを読み込んでから、もう一度スキャンしてください。';

  @override
  String healthLastChecked(String time) {
    return '前回の確認: $time';
  }

  @override
  String get healthRingSemanticsNoParts => '保管庫の状態、確認済みのパートなし';

  @override
  String healthRingSemanticsPercent(int percent) {
    return '保管庫の状態、$percent パーセント検証済み';
  }

  @override
  String get healthVerified => '検証済み';

  @override
  String healthPartStatus(int number, String status) {
    return 'パート $number · $status';
  }

  @override
  String healthPartStatusWithDetail(int number, String status, String detail) {
    return 'パート $number · $status · $detail';
  }

  @override
  String get viewerOpenFailed => 'このファイルを開けませんでした。';

  @override
  String get viewerOpeningFile => 'ファイルを開いています';

  @override
  String get viewerShowImageFailed => 'この画像を表示できませんでした。';

  @override
  String get viewerReadFileFailed => 'このファイルを読み取れませんでした。';

  @override
  String get viewerBinaryTooBigTitle => 'このファイルは大きすぎてプレビューできません';

  @override
  String viewerBinaryTooBigBody(String size) {
    return 'バイナリファイル（$size）のため、表示できる内容がありません。別のアプリで開くにはコピーを保存してください。';
  }

  @override
  String get viewerReadingDocument => '書類を読み込んでいます';

  @override
  String get viewerPreviousImage => '前の画像';

  @override
  String get viewerNextImage => '次の画像';

  @override
  String get viewerDoubleTapZoom => 'ダブルタップで拡大';

  @override
  String get viewerResetZoom => '拡大をリセット';

  @override
  String viewerPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String viewerPageSemantics(int current, int total, String name) {
    return '画像 $current / $total、$name';
  }

  @override
  String get viewerDeleteFailed => 'そのファイルを削除できませんでした。';

  @override
  String get viewerRestoreFailed => 'そのファイルを復元できませんでした。';

  @override
  String transfersActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件実行中',
    );
    return '$_temp0';
  }

  @override
  String get transfersLoadFailed => '転送を読み込めませんでした。';

  @override
  String get transfersEmptyTitle => '転送中のファイルはありません';

  @override
  String get transfersEmptyBody => '読み込んだファイルがここに表示されます。アップロードは Orbit を開いている間に実行され、この画面を離れても進捗は保持されます。';

  @override
  String get transfersBrowseLibrary => 'ライブラリを見る';

  @override
  String get transfersActionUnavailable => 'その操作は現在利用できません。';

  @override
  String get transfersCompletedSection => '完了済み';

  @override
  String get transfersPreparing => '準備中';

  @override
  String get transfersStateUploading => 'アップロード中';

  @override
  String get transfersStateWaiting => '待機中';

  @override
  String get transfersStatePaused => '一時停止中';

  @override
  String get transfersStateFailed => '失敗';

  @override
  String get transfersStateComplete => '完了';

  @override
  String get transfersStateCancelled => 'キャンセル済み';

  @override
  String get transfersEstimating => '計算中';

  @override
  String transfersSpeedLeft(String speed, String eta) {
    return '$speed · 残り $eta';
  }

  @override
  String transfersPartsProgress(int done, int total) {
    return '$done / $total パート';
  }

  @override
  String transfersBytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get transfersPausing => '一時停止しています…';

  @override
  String get transfersResuming => '再開しています…';

  @override
  String get transfersCancelling => 'キャンセルしています…';

  @override
  String get transfersRetrying => '再試行しています…';

  @override
  String get transfersPrioritizing => '優先しています…';

  @override
  String get transferPause => '一時停止';

  @override
  String get transferResume => '再開';

  @override
  String get transferPrioritize => '優先する';

  @override
  String transferCancelSemantics(String name) {
    return '$name のアップロードをキャンセル';
  }

  @override
  String transferPauseSemantics(String name) {
    return '$name のアップロードを一時停止';
  }

  @override
  String transferPrioritizeSemantics(String name) {
    return '$name のアップロードを優先';
  }

  @override
  String transferResumeSemantics(String name) {
    return '$name のアップロードを再開';
  }

  @override
  String transferRetrySemantics(String name) {
    return '$name のアップロードを再試行';
  }

  @override
  String get filterAll => 'すべて';

  @override
  String get filterImages => '画像';

  @override
  String get filterVideos => '動画';

  @override
  String get filterAudio => 'オーディオ';

  @override
  String get filterDocuments => '書類';

  @override
  String get filterOther => 'その他';

  @override
  String get settingsOcrTitle => '端末内 OCR';

  @override
  String settingsOcrSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0で写真や PDF の文字を認識します。テキストとタグは暗号化されたデータベースに保存され、サーバーには何も送信されません。';
  }

  @override
  String get settingsOcrSemantics => '端末内 OCR';

  @override
  String get settingsOcrSaveFailed => 'OCR の設定を保存できませんでした。';

  @override
  String get settingsResilienceSection => '耐障害性';

  @override
  String get settingsResilientTitle => '耐障害モード';

  @override
  String get settingsResilientSubtitle => '暗号化したパリティを 2 つ目の非公開 Telegram チャンネルに保存し、欠けたパートを再構築できるようにします。Telegram を使う保管庫で利用できます。保管庫を開き直すと適用されます。';

  @override
  String get settingsResilientSemantics => '耐障害モード';

  @override
  String get settingsResilientSaveFailed => '耐障害モードの設定を保存できませんでした。';

  @override
  String get viewerOcrTooltip => '文字を認識';

  @override
  String get ocrSheetTitle => '端末内 OCR';

  @override
  String ocrNotice(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0で実行されます。認識したテキストとタグは、暗号化された保管庫のデータベースに保存されます。';
  }

  @override
  String get ocrScanning => 'この端末で文字を読み取っています...';

  @override
  String get ocrUnavailable => 'この端末では端末内 OCR を利用できません。';

  @override
  String get ocrFailed => 'このファイルから文字を読み取れませんでした。';

  @override
  String get ocrEmpty => 'このファイルに文字は見つかりませんでした。';

  @override
  String get ocrBusy => 'OCR はすでに実行中です。';

  @override
  String get ocrRecognizedText => '認識したテキスト';

  @override
  String get ocrTagsLabel => 'タグ';

  @override
  String get ocrTagFieldHint => 'タグを追加';

  @override
  String get ocrTagAddTooltip => 'タグを追加';

  @override
  String ocrRemoveTagSemantics(String tag) {
    return 'タグ $tag を外す';
  }

  @override
  String get ocrScanAgain => 'もう一度スキャン';

  @override
  String ocrSaveFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0にタグを保存できませんでした。';
  }

  @override
  String get ocrSave => '保存';

  @override
  String ocrSaved(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0に保存しました。';
  }

  @override
  String get actionMove => '移動';

  @override
  String get actionCopy => 'コピー';

  @override
  String get actionShare => '共有';

  @override
  String get actionOpen => '開く';

  @override
  String get actionOpenWith => '別のアプリで開く';

  @override
  String get actionHistory => '履歴';

  @override
  String get actionFavorite => 'お気に入り';

  @override
  String get actionHide => 'アーカイブ';

  @override
  String get actionCompress => '圧縮';

  @override
  String get actionSelectAll => 'すべて選択';

  @override
  String get actionClearAll => 'すべて消去';

  @override
  String get actionCloseSelection => '選択を終了';

  @override
  String get actionUnlock => 'ロック解除';

  @override
  String get actionGo => '移動';

  @override
  String get actionDone => '完了';

  @override
  String get actionClear => '消去';

  @override
  String selectionCount(int count) {
    return '$count 件を選択中';
  }

  @override
  String commonVaultPath(String path) {
    return '保管庫 / $path';
  }

  @override
  String libraryLocationPath(String path) {
    return 'ライブラリ / $path';
  }

  @override
  String get detailsCreated => '作成日';

  @override
  String get sidebarQuickAccess => 'クイックアクセス';

  @override
  String get favoritesTitle => 'お気に入り';

  @override
  String get sidebarCategories => 'カテゴリ';

  @override
  String get hiddenItemsTitle => 'アーカイブ';

  @override
  String get storageTitle => 'ストレージ';

  @override
  String get sidebarRecentFolders => '最近のフォルダ';

  @override
  String hiddenItemShown(String name) {
    return '$name をライブラリに戻しました。';
  }

  @override
  String get hiddenUnhideFailed => 'その項目をアーカイブから戻せませんでした。';

  @override
  String get hiddenEmptyTitle => 'アーカイブは空です';

  @override
  String get hiddenEmptyBody => 'ライブラリからアーカイブに移動した項目がここに表示されます。';

  @override
  String get favoritesEmptyTitle => 'お気に入りはまだありません';

  @override
  String get favoritesEmptyBody => 'ファイルやフォルダにスターを付けると、ここに表示されます。';

  @override
  String get hiddenUnhideButton => 'アーカイブを解除';

  @override
  String get hiddenItemSubtitle => 'アーカイブ済み';

  @override
  String get libraryHideFromLibrary => 'アーカイブに移動';

  @override
  String get historyOpFolderCreated => 'フォルダを作成';

  @override
  String get historyOpVersionAdded => 'バージョンを追加';

  @override
  String get historyOpFileAdded => 'ファイルを追加';

  @override
  String historyOpAdded(String name) {
    return '$name を追加';
  }

  @override
  String get historyOpRenamed => '名前を変更';

  @override
  String historyOpRenamedTo(String name) {
    return '名前を $name に変更';
  }

  @override
  String get historyOpMoved => '移動';

  @override
  String get historyOpMovedToTrashLower => 'ゴミ箱に移動';

  @override
  String get historyOpMovedToTrash => 'ゴミ箱に移動';

  @override
  String get historyOpRestored => '復元';

  @override
  String get historyOpRestoredFromTrash => 'ゴミ箱から復元';

  @override
  String get historyOpPermanentlyDeleted => '完全に削除';

  @override
  String get historyOpDeletedPermanently => '完全に削除';

  @override
  String get historyOpCreatedFolder => 'フォルダを作成';

  @override
  String get historyOpImportedFile => 'ファイルを読み込み';

  @override
  String get historyLoadFailedTitle => '履歴を読み込めませんでした';

  @override
  String get historyEmptyTitle => '履歴はまだありません';

  @override
  String get historyEmptyBody => 'この項目への変更がここに表示されます。';

  @override
  String get favoriteRemove => 'お気に入りから外す';

  @override
  String get favoriteAdd => 'お気に入りに追加';

  @override
  String get favoriteRemoveShort => 'お気に入り解除';

  @override
  String get libraryBrowseArchive => '圧縮ファイルの中を見る';

  @override
  String get batchRenameTitle => '名前の一括変更';

  @override
  String batchSelected(int count) {
    return '$count 件を選択中';
  }

  @override
  String get batchPrefixLabel => '先頭に付ける文字';

  @override
  String get batchSuffixLabel => '末尾に付ける文字';

  @override
  String get batchAddNumbering => '番号を付ける';

  @override
  String get batchStartAtLabel => '開始番号';

  @override
  String batchRenamedMany(int count) {
    return '$count 件の名前を変更しました。';
  }

  @override
  String get batchRenameFailed => 'それらの項目の名前を変更できませんでした。';

  @override
  String movedCountToTrash(int count) {
    return '$count 件をゴミ箱に移動しました。';
  }

  @override
  String restoredCountItems(int count) {
    return '$count 件を復元しました。';
  }

  @override
  String get hiddenFromLibrary => 'アーカイブに移動しました。';

  @override
  String hiddenCountItems(int count) {
    return '$count 件をアーカイブに移動しました。';
  }

  @override
  String get libraryHideFailed => 'その項目をアーカイブに移動できませんでした。';

  @override
  String get favoriteAdded => 'お気に入りに追加しました。';

  @override
  String get favoriteRemoved => 'お気に入りから外しました。';

  @override
  String get favoriteUpdateFailed => 'お気に入りを更新できませんでした。';

  @override
  String get shareOutsideTitle => 'Orbit の外に共有しますか？';

  @override
  String shareCountTitle(int count) {
    return '$count 個のファイルを共有しますか？';
  }

  @override
  String shareCountOutsideTitle(int count) {
    return '$count 個のファイルを Orbit の外に共有しますか？';
  }

  @override
  String get openOutsideTitle => 'Orbit の外で開きますか？';

  @override
  String get outboundConfirmBody => '別のアプリが読み取れるよう、暗号化なしのコピーを一時フォルダに復号します。保管庫の外にある間、そのコピーは Orbit の暗号化で保護されません。';

  @override
  String recentShareConfirmBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '暗号化なしのコピーを Orbit の一時ストレージに復号し、他のアプリが読み取れるようにします。コピーはこの$_temp0に残ります。';
  }

  @override
  String get shareSelectFiles => '共有するファイルを選択してください。';

  @override
  String get shareUnavailable => '現在、共有を利用できません。';

  @override
  String get shareFilesFailed => 'それらのファイルを共有できませんでした。';

  @override
  String get openFileNoApp => 'そのファイルを開けるアプリがありません。';

  @override
  String get openFileFailed => 'そのファイルを開けませんでした。';

  @override
  String get shareFileFailed => 'そのファイルを共有できませんでした。';

  @override
  String get compressProgressSingle => '圧縮しています…';

  @override
  String compressProgressMany(int count) {
    return '$count 件を圧縮しています…';
  }

  @override
  String compressCreated(String name) {
    return '$name を作成しました。';
  }

  @override
  String get compressFailed => 'ZIP ファイルを作成できませんでした。';

  @override
  String libraryMovedToFolder(String name) {
    return '$name に移動しました。';
  }

  @override
  String get libraryMoveFailed => 'その項目を移動できませんでした。';

  @override
  String get libraryFolderUnavailable => 'そのフォルダは利用できなくなりました。';

  @override
  String get pickerMoveToTitle => '移動先';

  @override
  String get pickerCopyToTitle => 'コピー先';

  @override
  String get pickerMoveHere => 'ここに移動';

  @override
  String get pickerCopyHere => 'ここにコピー';

  @override
  String get pickerNoFolders => 'ここにフォルダはありません';

  @override
  String get pickerLoadFailed => 'フォルダを読み込めませんでした。';

  @override
  String pickerMovedOne(String destination) {
    return '1 件を $destination に移動しました。';
  }

  @override
  String pickerMovedMany(int count, String destination) {
    return '$count 件を $destination に移動しました。';
  }

  @override
  String pickerCopiedOne(String destination) {
    return '1 件を $destination にコピーしました。';
  }

  @override
  String pickerCopiedMany(int count, String destination) {
    return '$count 件を $destination にコピーしました。';
  }

  @override
  String get pickerMoveFailed => 'それらの項目を移動できませんでした。';

  @override
  String get pickerCopyFailed => 'それらの項目をコピーできませんでした。';

  @override
  String get archiveEmptyTitle => '空の圧縮ファイル';

  @override
  String get archiveEmptyBody => 'この ZIP ファイルには展開できる項目がありません。';

  @override
  String get archiveExtractionComplete => '展開が完了しました';

  @override
  String archiveMoreErrors(int count) {
    return 'ほか $count 件';
  }

  @override
  String get archiveOpenLibrary => 'ライブラリを開く';

  @override
  String get archiveOpenFailedTitle => '圧縮ファイルを開けませんでした';

  @override
  String get archiveReadFailed => 'この圧縮ファイルを読み取れませんでした。';

  @override
  String archiveExtractingProgress(int done, int total) {
    return '展開中 $done/$total';
  }

  @override
  String get archiveExtracting => '展開しています…';

  @override
  String get archiveExtractAll => 'すべて展開';

  @override
  String archiveEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項目',
    );
    return '$_temp0';
  }

  @override
  String archiveExtractedSummary(String files, String folders) {
    return '$filesと $foldersを展開しました。';
  }

  @override
  String archiveSkippedSummary(String entries) {
    return '$entriesをスキップしました。';
  }

  @override
  String archiveMoreErrorsInline(int count) {
    return '（ほか $count 件）';
  }

  @override
  String get storageEmptyTitle => 'ストレージはまだ使われていません';

  @override
  String get storageEmptyBody => '追加したファイルのサイズ、フォルダ、重複がここに表示されます。';

  @override
  String get storageLoadFailed => 'ストレージの詳細を読み込めませんでした。';

  @override
  String get storageStoredInVault => '保管庫に保存済み';

  @override
  String get storageInTrash => 'ゴミ箱の中';

  @override
  String get storageInTrashSubtitle => '削除したファイルは、ゴミ箱を空にするまで保持されます。';

  @override
  String get storageByCategory => 'カテゴリ別';

  @override
  String get storageByFolder => 'フォルダ別';

  @override
  String get storageNoLiveFolders => '使用中のフォルダはまだありません。';

  @override
  String get storageVaultRoot => '保管庫のルート';

  @override
  String get storageLargestFiles => 'サイズの大きいファイル';

  @override
  String get storageNoFiles => 'ファイルはまだありません。';

  @override
  String get storageDuplicates => '重複';

  @override
  String get storageNoDuplicates => '重複ファイルはありません。';

  @override
  String storageCopiesEach(int count, String size) {
    return '$count 個のコピー · 各 $size';
  }

  @override
  String storageReclaim(String size) {
    return '$size を解放可能';
  }

  @override
  String get tagsRenameTitle => 'タグの名前を変更';

  @override
  String get tagsTagNameLabel => 'タグ名';

  @override
  String get tagsNameEmpty => 'タグ名を入力してください。';

  @override
  String get tagsRenamed => 'タグの名前を変更しました。';

  @override
  String get tagsNothingToRename => '変更する名前がありません。';

  @override
  String get tagsRenameFailed => 'そのタグの名前を変更できませんでした。';

  @override
  String get tagsDeleteConfirmTitle => 'タグを削除しますか？';

  @override
  String tagsDeleteConfirmBody(String files) {
    return '$filesからこのタグを外しますか？ファイルは保管庫に残ります。';
  }

  @override
  String get tagsDeleted => 'タグを削除しました。';

  @override
  String get tagsDeleteFailed => 'そのタグを削除できませんでした。';

  @override
  String tagsFilesSheetTitle(String tag) {
    return '「$tag」タグの付いたファイル';
  }

  @override
  String get tagsFilesLoadFailed => 'このタグのファイルを読み込めませんでした。';

  @override
  String get tagsFilesEmpty => 'このタグの付いたファイルは見つかりませんでした。';

  @override
  String get tagsSearchHint => 'タグを検索';

  @override
  String get tagsLoadFailed => 'タグを読み込めませんでした。';

  @override
  String get tagsEmptyTitle => 'タグはまだありません';

  @override
  String get tagsEmptyBody => 'OCR で作成したタグや、ファイルに追加したタグがここに表示されます。';

  @override
  String get tagsNoMatchesTitle => '一致するタグはありません';

  @override
  String get tagsNoMatchesBody => 'もっと短い語で検索してください。';

  @override
  String get tagsDeleteTooltip => 'タグを削除';

  @override
  String get searchThisFolder => 'このフォルダ';

  @override
  String get searchDateAny => 'すべての日付';

  @override
  String get searchDateWeek => '今週';

  @override
  String get searchSizeAny => 'すべてのサイズ';

  @override
  String get searchSizeSmall => '小';

  @override
  String get searchSizeLarge => '大';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の結果',
    );
    return '$_temp0';
  }

  @override
  String get searchFirstResultsHint => '最初の 200 件を表示しています';

  @override
  String get trashEmptyAction => 'ゴミ箱を空にする';

  @override
  String get trashEmptyConfirmTitle => 'ゴミ箱を空にしますか？';

  @override
  String trashEmptyConfirmBody(String items) {
    return '$itemsを完全に削除しますか？この操作は取り消せません。';
  }

  @override
  String trashPurgeSelectedBody(int count) {
    return '$count 件を完全に削除しますか？この操作は取り消せません。';
  }

  @override
  String get trashEmptied => 'ゴミ箱を空にしました。';

  @override
  String get trashEmptyFailed => 'ゴミ箱を空にできませんでした。';

  @override
  String trashDeletedCount(int count) {
    return '$count 件を削除しました。';
  }

  @override
  String get viewerActionsSyncNote => '変更は暗号化された保管庫に同期されます。';

  @override
  String get viewerDetailsFormat => '形式';

  @override
  String get viewerDetailsUnavailable => '利用できません';

  @override
  String get viewerDetailsReading => '読み取り中…';

  @override
  String get viewerDetailsDimensions => '寸法';

  @override
  String get viewerSettingsTitle => 'ビューアの設定';

  @override
  String viewerThumbnailSemantics(int current, int total, String name) {
    return '画像 $current / $total を表示、$name';
  }

  @override
  String get viewerSettingsTooltip => 'ビューアの設定';

  @override
  String get viewerFilmstripTitle => 'サムネイル一覧';

  @override
  String get viewerFilmstripBody => '操作ボタンの上に前後のサムネイルを表示します。';

  @override
  String get viewerAutoplayTitle => '動画を自動再生';

  @override
  String get viewerAutoplayBody => '動画を開くとすぐに再生します。';

  @override
  String get viewerLoopTitle => '動画をループ再生';

  @override
  String get viewerLoopBody => '動画が終わったら最初から再生します。';

  @override
  String get viewerSettingsSaveFailed => 'ビューアの設定を保存できませんでした。';

  @override
  String get viewerFileStillSafeInVault => 'ファイルは保管庫に安全に残っています。';

  @override
  String get viewerNoMatches => '一致なし';

  @override
  String get findPreviousMatch => '前の一致';

  @override
  String get findNextMatch => '次の一致';

  @override
  String get viewerRotateTooltip => '回転';

  @override
  String get viewerMoreTooltip => 'その他';

  @override
  String get viewerOpenAsPlaintextTitle => '暗号化なしで開きますか？';

  @override
  String get viewerShareAsPlaintextTitle => '暗号化なしで共有しますか？';

  @override
  String viewerPlaintextDialogBody(String name) {
    return '別のアプリで使えるよう、「$name」を orbit-tmp 内の暗号化なしの一時コピーに復号します。';
  }

  @override
  String get documentDecreaseTextSize => '文字を小さく';

  @override
  String get documentIncreaseTextSize => '文字を大きく';

  @override
  String get documentResetTextSize => '文字サイズをリセット';

  @override
  String get documentFindInDocument => '書類内を検索';

  @override
  String get documentCloseFind => '検索を閉じる';

  @override
  String get pdfOnlyWebEmailLinks => '開けるのは Web とメールのリンクだけです。';

  @override
  String get pdfOpenExternalLinkTitle => '外部リンクを開きますか？';

  @override
  String get pdfOpenLinkFailed => 'リンクを開けませんでした。';

  @override
  String get pdfOutline => '目次';

  @override
  String get pdfCloseOutline => '目次を閉じる';

  @override
  String get pdfUntitled => '無題';

  @override
  String get pdfSearchPrompt => 'この書類を検索するには入力してください';

  @override
  String get pdfSearching => '検索中...';

  @override
  String pdfSearchingFound(int count) {
    return '検索中... $count 件見つかりました';
  }

  @override
  String get pdfOpening => 'PDF を開いています';

  @override
  String get pdfOpenFailedTitle => 'この PDF を開けませんでした。';

  @override
  String get pdfPasswordNeededBody => 'この PDF を開くにはパスワードが必要です。ファイルは保管庫に安全に残っています。';

  @override
  String get pdfSearchHint => '書類内を検索';

  @override
  String get pdfCloseSearch => '検索を閉じる';

  @override
  String get pdfPreviousPage => '前のページ';

  @override
  String get pdfNextPage => '次のページ';

  @override
  String get pdfGoToPage => 'ページへ移動';

  @override
  String pdfPageIndicator(int page, int pages) {
    return '$page / $pages ページ';
  }

  @override
  String get pdfDayMode => '昼モード';

  @override
  String get pdfNightMode => '夜モード';

  @override
  String get pdfPasswordRequired => 'パスワードが必要です';

  @override
  String get pdfPasswordWrong => 'パスワードが違います。もう一度お試しください。';

  @override
  String get pdfPasswordProtected => 'この PDF はパスワードで保護されています。';

  @override
  String get pdfShowPassword => 'パスワードを表示';

  @override
  String get pdfHidePassword => 'パスワードを隠す';

  @override
  String pdfPageRangeError(int count) {
    return '1 から $count までのページを入力してください。';
  }

  @override
  String get pdfPageNumberLabel => 'ページ番号';

  @override
  String get mediaNoFurtherDetails => 'これ以上の詳細はありません。';

  @override
  String get mediaPlaybackFailed => '再生できませんでした。';

  @override
  String get mediaBackgroundStopped => 'バックグラウンド再生を停止しました';

  @override
  String get mediaPlayingInBackground => 'バックグラウンドで再生中';

  @override
  String get mediaBackgroundUnavailable => 'バックグラウンド再生は利用できません';

  @override
  String get mediaTracksTitle => '音声と字幕';

  @override
  String get mediaSubtitles => '字幕';

  @override
  String get mediaTracksOff => 'オフ';

  @override
  String get mediaNoEmbeddedTracks => '埋め込みトラックはありません。';

  @override
  String get mediaPlaybackDetails => '再生の詳細';

  @override
  String get mediaOpening => 'メディアを開いています';

  @override
  String mediaCannotPlay(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0ではこのファイルを再生できません。';
  }

  @override
  String get mediaUnlockControls => '操作のロックを解除';

  @override
  String get mediaLockControls => '操作をロック';

  @override
  String get mediaBack10Seconds => '10 秒戻る';

  @override
  String get mediaForward10Seconds => '10 秒進む';

  @override
  String get mediaMute => 'ミュート';

  @override
  String get mediaUnmute => 'ミュート解除';

  @override
  String get mediaPictureInPicture => 'ピクチャインピクチャ';

  @override
  String get mediaExitFullscreen => '全画面を終了';

  @override
  String get mediaFullscreen => '全画面';

  @override
  String get mediaReplay => 'もう一度再生';

  @override
  String get mediaPlay => '再生';

  @override
  String get mediaStopBackground => 'バックグラウンド再生を停止';

  @override
  String get mediaPlayInBackground => 'バックグラウンドで再生';

  @override
  String get mediaPlaybackSpeed => '再生速度';

  @override
  String get mediaFitContain => '全体を表示';

  @override
  String get mediaFitCover => '切り抜いて表示';

  @override
  String get mediaFitFill => '引き伸ばす';

  @override
  String mediaFitHint(String fit) {
    return '画面: $fit';
  }

  @override
  String mediaVideoFitTooltip(String fit) {
    return '動画の表示: $fit';
  }

  @override
  String mediaVolumeHint(int percent) {
    return '音量 $percent%';
  }

  @override
  String mediaBrightnessHint(int percent) {
    return '明るさ $percent%';
  }

  @override
  String get mediaOrientationTooltip => '画面の向き';

  @override
  String get mediaOrientationAuto => '自動回転';

  @override
  String get mediaOrientationPortrait => '縦向き';

  @override
  String get mediaOrientationLandscape => '横向き';

  @override
  String mediaOrientationHint(String mode) {
    return '向き: $mode';
  }

  @override
  String get lockUnlockTitle => 'Orbit のロックを解除';

  @override
  String get lockSubtitle => 'Orbit はロックされています';

  @override
  String get lockDescription => '保管庫を開くには、画面ロックで本人確認をしてください。';

  @override
  String get lockScreenBody => '保管庫にアクセスするには、画面ロックで本人確認をしてください。';

  @override
  String get lockAuthCanceled => '認証がキャンセルされました。もう一度お試しください。';

  @override
  String get settingsAppLockSaveFailed => 'アプリロックの設定を保存できませんでした。';

  @override
  String settingsAppLockNoScreenLock(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '先に$_temp0の画面ロックを設定してください。';
  }

  @override
  String get settingsAppLockEnableTitle => 'アプリロックを有効にする';

  @override
  String get settingsAppLockConfirmSubtitle => '画面ロックを確認';

  @override
  String get settingsAppLockConfirmDescription => 'Orbit を開くときに画面ロックが必要になります。';

  @override
  String get settingsAppLockVerifyFailed => '画面ロックを確認できませんでした。';

  @override
  String get settingsAppLockTitle => 'アプリロック';

  @override
  String get settingsAppLockSubtitle => 'Orbit を開くときに画面ロックを要求します';

  @override
  String get settingsBlockScreenshotsTitle => 'スクリーンショットを禁止';

  @override
  String get settingsBlockScreenshotsSubtitle => 'スクリーンショットと最近使ったアプリで Orbit を隠します';

  @override
  String get settingsLockAfter => 'ロックまでの時間';

  @override
  String get settingsLockImmediately => 'すぐに';

  @override
  String get settingsLockOneMinute => '1 分';

  @override
  String get settingsLockFiveMinutes => '5 分';

  @override
  String get settingsDataPrivacySection => 'データとプライバシー';

  @override
  String get settingsColorSchemeLabel => '配色';

  @override
  String get settingsAccentLabel => 'アクセントカラー';

  @override
  String get settingsAccentOrbitBlue => 'Orbit ブルー';

  @override
  String get settingsAccentDynamic => 'ダイナミック';

  @override
  String get settingsOpenSourceSection => 'オープンソースと法的情報';

  @override
  String get settingsSecurityLockOn => 'オン';

  @override
  String get settingsSecurityLockOff => 'オフ';

  @override
  String get settingsBackupStatusConnected => 'Telegram';

  @override
  String get settingsBackupStatusWifi => 'Wi-Fi';

  @override
  String get settingsBackupStatusLocal => 'ローカル';

  @override
  String settingsOcrShortSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0で写真や PDF の文字を認識します。データが$_temp1の外に出ることはありません。';
  }

  @override
  String settingsVersionLabel(String version) {
    return 'バージョン $version';
  }

  @override
  String get librarySortTooltip => '並べ替え';

  @override
  String get librarySortDate => '日付';

  @override
  String get librarySortAscending => '昇順';

  @override
  String get librarySortDescending => '降順';

  @override
  String get librarySortFoldersFirst => 'フォルダを先に表示';

  @override
  String get libraryFilterTooltip => '種類で絞り込む';

  @override
  String get libraryDragToMoveHint => 'フォルダにドラッグして移動';

  @override
  String get shareFoldersUnsupported => 'フォルダは共有できません。';

  @override
  String get shareLimitExceeded => '一度に共有できるのは 50 個までです。';

  @override
  String get shareOrbitFilesTitle => 'Orbit のファイルを共有';

  @override
  String get sharePrepareFailed => '共有するファイルを準備できませんでした。';

  @override
  String trashDeletedOn(String date) {
    return '$date に削除';
  }

  @override
  String get homeFoldersTitle => 'フォルダ';

  @override
  String get welcomeSlide2Title => 'あなたのクラウド。仲介者はゼロ。';

  @override
  String welcomeSlide2Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'ファイルは$_temp0を離れる前に暗号化され、自分専用の非公開 Telegram チャンネルに保存されます。';
  }

  @override
  String get welcomeSlide3Title => '鍵を持つのはあなただけ';

  @override
  String welcomeSlide3Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'デバイス',
        'pc': 'デバイス',
        'other': '端末',
      },
    );
    return '24 個の単語を一度保存しておけば、どの$_temp0でも保管庫を開けます。他の誰にも再設定できません。';
  }

  @override
  String welcomeSlideIndicator(int current, int total) {
    return 'スライド $current / $total';
  }

  @override
  String transfersSummaryLive(int active, int total) {
    return '$active/$total 実行中';
  }

  @override
  String transfersSummaryQueued(int count) {
    return '$count 件待機中';
  }

  @override
  String transfersSummaryIssue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の問題',
    );
    return '$_temp0';
  }

  @override
  String transfersSummaryDone(int count) {
    return '$count 件完了';
  }

  @override
  String transfersRateLimitCooldown(int seconds) {
    return 'Telegram の要請で一時停止中 · $seconds 秒後に再開';
  }

  @override
  String get transfersRateLimitHardPaused => '長時間または繰り返しのレート制限を受けたため、アカウント保護のために Telegram の同期を自動で一時停止しました。数分待ってから再開してください。';

  @override
  String get transfersRateLimitResume => '再開';

  @override
  String get telegramCredentialsGuidedSubtitle => '最初の一度だけの設定です（約 60 秒）。自分専用の無料 Telegram API キーを作成し、保管庫を自分のアカウントだけで動かします。';

  @override
  String get telegramGuideStep1Title => 'Telegram の開発者ページを開く';

  @override
  String get telegramGuideStep1Body => '電話番号でサインインし、API development tools をタップします。';

  @override
  String get telegramGuideStep2Title => '無料のアプリキーを作成';

  @override
  String get telegramGuideStep2Body => 'App title と Short name に好きな名前（OrbitVault など）を入力し、Android を選び、URL は空のまま Create application をタップします。';

  @override
  String get telegramGuideStep3Title => 'コピーして Orbit に戻る';

  @override
  String get telegramGuideStep3Body => 'App api_id と App api_hash をコピーして（2 行まとめても可）戻ると、Orbit が自動で入力します。';

  @override
  String get telegramPasteFromClipboard => 'クリップボードから貼り付け';

  @override
  String get telegramClipboardNothingFound => 'クリップボードに API ID または 32 文字の API hash が見つかりませんでした。my.telegram.org からコピーして、もう一度お試しください。';

  @override
  String get telegramApiHashInvalidLength => 'API hash は 32 文字の英数字です。';

  @override
  String get telegramRiskNotice => '自分のキーを使うと、アカウントを共有の通信から切り離せます。Telegram は非公式の保存先のため、サブアカウントの使用と別のバックアップの保管をおすすめします。';

  @override
  String get settingsTelegramByoTitle => '自分の Telegram API キーを使う';

  @override
  String get settingsTelegramByoBody => '共有キーは全 Orbit ユーザーの通信をまとめるため、レート制限や利用停止のリスクが高まり、制限や失効によって同期が止まることがあります。my.telegram.org で取得した自分専用の無料キーなら、アカウントを切り離し、同期を自分で管理できます。ファイルと Orbit Vault チャンネルが削除されることはありません。電話のコードを一度確認するだけです。';

  @override
  String get settingsTelegramByoAction => '自分のキーに切り替える';

  @override
  String get settingsTelegramByoConfirmTitle => '自分の API キーに切り替えますか？';

  @override
  String get settingsTelegramByoConfirmBody => '個人のキーは、通信が他の Orbit ユーザーとまとめられないため、共有キーより安全です。ファイルと Orbit Vault チャンネルはそのまま残ります。電話のコードを一度確認するだけです。';

  @override
  String get settingsTelegramByoConfirmAction => '続ける';

  @override
  String get settingsTelegramPersonalKeyTitle => '個人用 Telegram API キー';

  @override
  String settingsTelegramPersonalKeySubtitle(String lastFour) {
    return '自分のキーを使用中 · API ID ···$lastFour';
  }

  @override
  String get settingsTelegramChangeKeyAction => 'キーを変更';

  @override
  String get settingsTelegramSwitchFailed => 'Telegram API キーを切り替えられませんでした。既存の保管庫とファイルに変更はありません。もう一度お試しください。';

  @override
  String get errorGeneric => '問題が発生しました。もう一度お試しください。';

  @override
  String get errorEnterName => '名前を入力してください。';

  @override
  String get errorFolderInsideItself => 'フォルダをそれ自体の中に入れることはできません。';

  @override
  String get errorChooseLiveFolder => '使用中のフォルダを保存先に選んでください。';

  @override
  String get errorExportInsideApp => 'Orbit のアプリデータの外にある書き出し先を選んでください。';

  @override
  String get errorOnlyTrashPurged => '完全に削除できるのはゴミ箱の中の項目だけです。';

  @override
  String get errorStagedFileMissing => 'アップロード待ちのファイルが見つかりません。';

  @override
  String get errorDestinationGone => 'その保存先フォルダはもう存在しません。';

  @override
  String get errorFileChanged => '追加中にそのファイルが変更されました。';

  @override
  String get errorFileGone => 'そのファイルはもう存在しません。';

  @override
  String get errorItemGone => 'その項目はもう存在しません。';

  @override
  String get errorNoStoredContent => 'このファイルには保存された内容がありません。';

  @override
  String get errorTypeNotPlayable => 'この種類のファイルは再生できません。';

  @override
  String errorFileOverLimit(String limit) {
    return 'そのファイルは上限の $limit を超えています。';
  }

  @override
  String errorFilesOverLimit(String limit) {
    return 'それらのファイルは上限の $limit を超えています。';
  }

  @override
  String errorTooManyParts(String limit) {
    return 'そのファイルには $limit 個を超えるパートが必要です。';
  }

  @override
  String errorZipTooLarge(String limit) {
    return '圧縮ファイルが $limit を超えています。';
  }

  @override
  String errorZipExpandsTooLarge(String limit) {
    return '展開すると $limit を超えます。';
  }

  @override
  String errorZipEntryTooLarge(String limit) {
    return '項目が $limit を超えています。';
  }

  @override
  String errorZipTooManyEntries(String limit) {
    return '圧縮ファイルの項目数が $limit を超えています。';
  }

  @override
  String get errorZipInvalid => '有効な ZIP ファイルではありません。';

  @override
  String get errorZipEncrypted => '暗号化された ZIP ファイルには対応していません。';

  @override
  String get errorZipSymlink => 'シンボリックリンクには対応していません。';

  @override
  String errorZipUnsafePath(String path) {
    return '安全でないパスをスキップしました: $path';
  }

  @override
  String get errorCompressNothing => '圧縮する項目を 1 つ以上選択してください。';

  @override
  String get errorCompressItemGone => '選択した項目の一部がもう存在しません。';

  @override
  String errorCompressTooLarge(String limit) {
    return '選択したファイルが $limit を超えています。';
  }

  @override
  String get bootstrapFailureVaultFolderReconnect => '保管庫のフォルダが見つかりませんでした。再接続するか復元してから、もう一度お試しください。';

  @override
  String get updateErrorDownload => '更新をダウンロードできませんでした。';

  @override
  String get updateErrorFileGone => 'ダウンロードした更新は利用できなくなりました。';

  @override
  String get updateErrorInstaller => 'インストーラーを起動できませんでした。';

  @override
  String get updateErrorVerify => '更新を検証できませんでした。';

  @override
  String get transferFailed => '転送に失敗しました。';

  @override
  String transferFloodWait(int seconds) {
    return 'Telegram から $seconds 秒待つよう求められました。';
  }

  @override
  String get transferNotificationTitle => 'Orbit が転送中です';

  @override
  String transferNotificationProgress(int percent) {
    return '$percent% 完了';
  }

  @override
  String get transferNotificationChannel => '読み込みの実行中に表示されます。';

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
    return '$hours 時間 $minutes 分';
  }

  @override
  String dateDayMonth(String weekday, int day, String month) {
    return '$month$day日($weekday)';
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
    return 'トラック $number';
  }

  @override
  String get previewPasswordTitle => 'この書類はパスワードで保護されています';

  @override
  String get previewPasswordBody => 'プレビューするにはパスワードを解除してください。';

  @override
  String previewDetected(String format) {
    return 'ファイルの内容から $format と判定しました。';
  }

  @override
  String get previewFileEmpty => 'このファイルは空です。';

  @override
  String get previewSvgSource => 'SVG のソースを表示しています。';

  @override
  String previewFirstOf(String shown, String total) {
    return '$total のうち最初の $shown を表示しています。';
  }

  @override
  String previewTruncated(int count) {
    return 'プレビューは $count 文字までです。';
  }

  @override
  String get previewUnavailable => 'この形式はプレビューできません';

  @override
  String previewHexFirst(int count) {
    return '最初の $count バイトを 16 進数で表示しています。';
  }

  @override
  String get previewHexHeader => 'ファイル先頭の 16 進数プレビューです。';

  @override
  String get previewFileTooLarge => 'このファイルは大きすぎてプレビューできません。';

  @override
  String get previewDocumentTooLarge => 'この書類は大きすぎてプレビューできません。';

  @override
  String get previewTooManyParts => 'このファイルは構成要素が多すぎてプレビューできません。';

  @override
  String get previewDamaged => 'この書類を読み取れませんでした。破損している可能性があります。';

  @override
  String get previewReadDocumentFailed => 'この書類を読み取れませんでした。';

  @override
  String get previewReadWordFailed => 'この Word 文書を読み取れませんでした。';

  @override
  String get previewReadSpreadsheetFailed => 'このスプレッドシートを読み取れませんでした。';

  @override
  String get previewReadPresentationFailed => 'このプレゼンテーションを読み取れませんでした。';

  @override
  String get previewReadBookFailed => 'この本を読み取れませんでした。';

  @override
  String get previewNoText => '読み取れる文字が見つかりませんでした。';

  @override
  String get previewNoTextLegacy => 'この旧形式のファイルに読み取れる文字は見つかりませんでした。';

  @override
  String get previewNoTextPresentation => 'このプレゼンテーションに読み取れる文字は見つかりませんでした。';

  @override
  String get previewLegacyPartial => '旧形式は一部のみプレビューできます。';

  @override
  String get previewLegacyParsed => '旧形式です。抽出したテキストを表示しています。書式やメディアが欠けている場合があります。';

  @override
  String get previewLegacyRecovered => '旧形式です。復元したテキストを表示しています。書式や一部の内容が欠けている場合があります。';

  @override
  String previewSlidesLimit(int count) {
    return '最初の $count 枚のスライドのみ抽出しました。';
  }

  @override
  String previewSectionsLimit(int count) {
    return '最初の $count セクションのみ抽出しました。';
  }

  @override
  String get previewCellsOmitted => '一部のシート、行、セルは省略されました。';

  @override
  String get previewContentOmitted => '一部の内容は省略されました。';

  @override
  String get previewBinaryWorkbook => 'バイナリ形式のブックから抽出したテキストです。一部の内容が欠けている場合があります。';

  @override
  String previewSheetName(int number) {
    return 'シート $number';
  }

  @override
  String localVaultCreate(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この$_temp0に保管庫を作成';
  }

  @override
  String get localVaultBody => 'ファイルは暗号化され、選んだフォルダに保存されます。';

  @override
  String get syncTitle => 'Telegram と同期';

  @override
  String syncSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'ファイルとフォルダの暗号化したコピーを、自分専用の非公開 Telegram チャンネルに保存します。ファイルはこの$_temp0に残ります。';
  }

  @override
  String syncOffNote(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '同期をオフにすると、コピーはこの$_temp0にしかありません。後で「設定」からオンにできます。';
  }

  @override
  String get syncStatusOff => 'オフ';

  @override
  String get syncStatusNotConnected => 'Telegram 未接続';

  @override
  String get syncStatusPaused => '一時停止中';

  @override
  String get syncStatusSyncing => '同期中';

  @override
  String get syncStatusWaiting => '待機中';

  @override
  String get syncStatusAttention => '確認が必要';

  @override
  String get syncStatusUpToDate => '最新の状態';

  @override
  String syncLast(String when) {
    return '最終同期: $when';
  }

  @override
  String syncFirstWarning(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '最初の同期が終わるまでは、この$_temp0を失うとファイルも失われます。リカバリーフレーズだけでは取り戻せません。';
  }

  @override
  String get syncWaitingBody => 'Orbit が自動的に再試行します。';

  @override
  String get syncNotConnectedBody => 'サインインするまで何もアップロードされません。';

  @override
  String get syncProblemConnection => 'Telegram アカウントに接続できませんでした。接続を確認するか、もう一度サインインしてください。';

  @override
  String syncProblemElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'この保管庫は別のデバイスで変更されました。その変更を失わないよう同期を停止しました。この$_temp0のファイルは安全です。';
  }

  @override
  String syncProblemUpload(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'アップロードの失敗が続いています。この$_temp0のファイルは安全です。Orbit は再試行を続けます。';
  }

  @override
  String get syncConnect => '接続';

  @override
  String get syncPause => '一時停止';

  @override
  String get syncResume => '再開';

  @override
  String get syncOnConfirmTitle => 'この保管庫を Telegram と同期しますか？';

  @override
  String get syncOffTitle => '同期をオフにしますか？';

  @override
  String syncOffBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'ファイルはこの$_temp0に残ります。Telegram のコピーも残りますが、更新されなくなります。';
  }

  @override
  String get syncOffKeep => 'コピーを残す';

  @override
  String get syncOffDelete => 'コピーを削除';

  @override
  String get syncDeleteTitle => 'Telegram のコピーを削除しますか？';

  @override
  String syncDeleteBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '暗号化したコピーを Telegram から完全に削除します。残るコピーはこの$_temp0にあるものだけです。';
  }

  @override
  String get syncDeleted => 'Telegram のコピーを削除しました。';

  @override
  String get syncDeleteFailed => '同期はオフになりましたが、Telegram のコピーを削除できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get syncDeleteCopy => 'Telegram のコピーを削除';

  @override
  String keepLocalTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'ファイルをこの$_temp0に保存';
  }

  @override
  String keepLocalSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'すべてダウンロードし、メインのコピーをこの$_temp0に置きます。その後、同期をオンまたはオフにできます。';
  }

  @override
  String keepLocalConfirmTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'ファイルをこの$_temp0に保存しますか？';
  }

  @override
  String keepLocalConfirmBody(String device, String size) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return '$size の暗号化ファイルを保管庫フォルダにダウンロードして確認します。リカバリーフレーズと Telegram のコピーはそのまま残り、同期はオンで始まります。\n\nその後は、この$_temp0でのみ保管庫を変更してください。別のデバイスでの変更はここに反映されず、同期が停止します。';
  }

  @override
  String get keepLocalAction => 'ダウンロード';

  @override
  String get keepLocalProgressTitle => '保管庫をダウンロード中';

  @override
  String get keepLocalProgressBody => 'Orbit を開いたままにしてください。中止しても保管庫はそのままで、後で続行できます。完了すると Orbit が再読み込みされます。';

  @override
  String get keepLocalPreparing => '保管庫を確認しています...';

  @override
  String get keepLocalStop => '中止';

  @override
  String get keepLocalStopped => 'ダウンロードを中止しました。保管庫は変更されていません。';

  @override
  String get keepLocalUnfinished => '先に「転送」のアップロードを完了またはキャンセルしてから、もう一度お試しください。';

  @override
  String keepLocalElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac ',
        'pc': ' PC ',
        'other': '端末',
      },
    );
    return 'Telegram のファイル一覧がこの$_temp0と一致しません。別のデバイスで保管庫が変更された可能性があります。何も変更されていません。';
  }

  @override
  String get keepLocalFailed => 'ダウンロードを完了できませんでした。保管庫は変更されていません。接続と空き容量を確認し、もう一度お試しいただくと続行します。';

  @override
  String get macHome => 'ホーム';

  @override
  String get macForward => '進む';

  @override
  String get macShowSidebar => 'サイドバーを表示';

  @override
  String get macHideSidebar => 'サイドバーを隠す';

  @override
  String get macAdd => '追加';

  @override
  String get macMenuFile => 'ファイル';

  @override
  String get macMenuEdit => '編集';

  @override
  String get macMenuView => '表示';

  @override
  String get macMenuGo => '移動';

  @override
  String get macMenuWindow => 'ウインドウ';

  @override
  String get macMoveTo => '移動先を選択…';

  @override
  String get macCopyTo => 'コピー先を選択…';

  @override
  String get macMoveToTrash => 'ゴミ箱に移動';

  @override
  String get macDeselectAll => '選択を解除';

  @override
  String get macToggleSidebar => 'サイドバーを表示/非表示';

  @override
  String get macEnclosingFolder => '上の階層のフォルダ';

  @override
  String get macRedo => 'やり直す';

  @override
  String get macCut => 'カット';

  @override
  String get macPaste => 'ペースト';

  @override
  String get macMenuHelp => 'ヘルプ';

  @override
  String get macShortcutsTitle => 'キーボードショートカット';

  @override
  String get macHelpSelecting => '選択';

  @override
  String get macHelpFiles => 'ファイルとフォルダ';

  @override
  String get macHelpWindow => 'ウインドウ';

  @override
  String get macHelpSelectOne => '1 項目を選択';

  @override
  String get macHelpSelectRange => '範囲を選択';

  @override
  String get macHelpSelectMore => '1 項目を追加または解除';

  @override
  String get macHelpSelectBox => '囲んで選択';

  @override
  String get macHelpMoveSelection => '選択を移動';

  @override
  String get macHelpExtendSelection => '選択範囲を広げる';

  @override
  String get macHelpMoreActions => 'その他の操作';

  @override
  String get macHelpClick => 'クリック';

  @override
  String get macHelpDoubleClick => 'ダブルクリック';

  @override
  String get macHelpShiftClick => 'Shift + クリック';

  @override
  String get macHelpCommandClick => 'Command + クリック';

  @override
  String get macHelpRightClick => '右クリック';

  @override
  String get macHelpDrag => '空いている場所からドラッグ';

  @override
  String get macFilterFolders => 'フォルダを絞り込む';

  @override
  String macAddingFiles(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のファイル',
    );
    return '$_temp0を追加中 · $percent%';
  }

  @override
  String get detailsBackup => 'バックアップ';

  @override
  String get backupOnTelegram => 'Telegram にあります';

  @override
  String get backupWaiting => 'アップロード待ち';

  @override
  String backupLocalOnly(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': ' Mac',
        'pc': ' PC',
        'other': 'スマートフォン',
      },
    );
    return 'この$_temp0のみ';
  }

  @override
  String get macCompressing => '圧縮中…';

  @override
  String get macDeletingRemote => 'Telegram から削除中…';

  @override
  String get macDeleteWaiting => 'Telegram からの削除待ち';

  @override
  String get macDeleteKept => '別のデバイスがこの保管庫を変更したため、削除したファイルは Telegram に残されています';

  @override
  String get trashDeleteRemoteNote => 'Telegram 上の暗号化されたコピーも削除されます。リカバリーフレーズでも元に戻せません。';

  @override
  String get macSyncOff => '同期はオフです';

  @override
  String macSyncProgress(int done, int total) {
    return '同期中 $done/$total';
  }

  @override
  String macUndoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': '移動を元に戻す',
        'copy': 'コピーを元に戻す',
        'rename': '名前の変更を元に戻す',
        'trash': 'ゴミ箱への移動を元に戻す',
        'newFolder': '新規フォルダを元に戻す',
        'other': '元に戻す',
      },
    );
    return '$_temp0';
  }

  @override
  String macRedoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': '移動をやり直す',
        'copy': 'コピーをやり直す',
        'rename': '名前の変更をやり直す',
        'trash': 'ゴミ箱への移動をやり直す',
        'newFolder': '新規フォルダをやり直す',
        'other': 'やり直す',
      },
    );
    return '$_temp0';
  }

  @override
  String get macUndone => '元に戻しました。';

  @override
  String get macRedone => 'やり直しました。';

  @override
  String get macUndoFailed => '実行できませんでした。何も変更されていません。';

  @override
  String get macDuplicate => '複製';

  @override
  String macDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を複製しました。',
    );
    return '$_temp0';
  }

  @override
  String get macMoveHere => 'ここに移動';

  @override
  String get macNothingToPaste => '先に Orbit か Finder でファイルをコピーしてから、ペーストしてください。';

  @override
  String get macHelpDragMove => 'フォルダへドラッグ';

  @override
  String get macHelpDragCopy => 'Option + ドラッグ';

  @override
  String get errorPlacesChanged => 'これらの項目はその後変更されたため、何も変更しませんでした。';

  @override
  String get errorFolderNotEmpty => 'このフォルダには項目が入っているため、残しました。';

  @override
  String clashTitle(String name) {
    return '“$name”はすでにあります';
  }

  @override
  String clashBody(String folder) {
    return '$folder には同じ名前の項目がすでにあります。';
  }

  @override
  String get clashReplaceNote => '置き換えると、既存の項目はゴミ箱に移動します。';

  @override
  String get clashMergeNote => '結合すると、すべてが 1 つのフォルダに入ります。同じ名前のファイルは両方残ります。';

  @override
  String get clashKeepBoth => '両方残す';

  @override
  String get clashReplace => '置き換える';

  @override
  String get clashMerge => '結合';

  @override
  String get clashSkip => 'スキップ';

  @override
  String clashApplyAll(int count) {
    return 'すべてに適用（残り $count 件）';
  }

  @override
  String get errorNameTaken => 'その名前はこのフォルダですでに使われています。';

  @override
  String get renameExtensionTitle => '拡張子を変更しますか？';

  @override
  String renameExtensionBody(String name) {
    return 'ファイル名は“$name”になります。開けなくなる可能性があります。';
  }

  @override
  String get renameExtensionKeep => '拡張子を残す';

  @override
  String get renameExtensionChange => '変更';

  @override
  String macRenameTitle(int count) {
    return '$count 件の名前を変更';
  }

  @override
  String get macRenameReplaceMode => '文字を置換';

  @override
  String get macRenameAddMode => '文字を追加';

  @override
  String get macRenameNumberMode => '番号を付ける';

  @override
  String get macRenameFind => '検索';

  @override
  String get macRenameWith => '置換後';

  @override
  String get macRenameBefore => '名前の前';

  @override
  String get macRenameAfter => '名前の後';

  @override
  String get macRenameBase => '名前';

  @override
  String get macRenameProblem => '空の名前、またはすでに使われている名前があります。';

  @override
  String get trashSearchHint => 'ゴミ箱を検索';

  @override
  String get trashFolderEmpty => 'このフォルダは空です。';

  @override
  String trashTotalSize(String size) {
    return '合計サイズ: $size。';
  }

  @override
  String get trashRestoreAskTitle => 'どこに戻しますか？';

  @override
  String get trashRestoreInTrash => '元のフォルダもゴミ箱にあります。';

  @override
  String get trashRestoreGone => '元のフォルダはもうありません。';

  @override
  String get trashRestoreFolderToo => 'フォルダも戻す';

  @override
  String get trashRestoreChoose => 'フォルダを選択…';

  @override
  String get trashRestoreTo => '復元先';

  @override
  String get trashDateDeleted => '削除日';

  @override
  String get macImportPreparing => '読み込みを準備中…';

  @override
  String macImportProgress(int done, int total) {
    return '読み込み中 $done/$total';
  }

  @override
  String macImportPaused(int done, int total) {
    return '読み込みを一時停止中 · $done/$total';
  }

  @override
  String get macImportCancel => '読み込みをキャンセル';

  @override
  String get macImportTitle => 'これらのファイルを読み込みますか？';

  @override
  String macImportTooLarge(int count) {
    return '4 GB の上限を超えるため除外: $count';
  }

  @override
  String macImportDuplicates(int count) {
    return 'すでに保管庫にあるファイルをスキップ（$count）';
  }

  @override
  String macImportNoSpace(String needed, String free) {
    return '空き容量が足りません。$needed 必要ですが、空きは $free です。';
  }

  @override
  String get macImportNothing => '読み込めるものがありません。';

  @override
  String macImportDone(int count) {
    return '追加したファイル: $count';
  }

  @override
  String macImportStopped(int count) {
    return '読み込みを停止しました。追加したファイル: $count';
  }

  @override
  String get macImportFailedTitle => '一部のファイルを読み込めませんでした';

  @override
  String get macImportLink => 'リンクは読み込まれません。';

  @override
  String get macImportChoose => '読み込むファイルやフォルダを選択してください。元の項目はそのまま残ります。';

  @override
  String get errorDiskFull => '空き容量が足りません。';

  @override
  String get macExport => '書き出す';

  @override
  String get macExportMessage => '保存先を選択してください。書き出したファイルは暗号化されません。';

  @override
  String macExporting(int done, int total) {
    return '書き出し中 $done/$total';
  }

  @override
  String macExportDone(int count) {
    return '書き出したファイル: $count';
  }

  @override
  String macExportStopped(int count) {
    return '書き出しを停止しました。書き出したファイル: $count';
  }

  @override
  String get macExportFailedTitle => '一部のファイルを書き出せませんでした';

  @override
  String get clashOverwriteNote => '置き換えると既存のファイルが上書きされます。取り消せません。';

  @override
  String get transfersClearCompleted => '完了した転送を消去';

  @override
  String get transfersClearFailed => 'リストを消去できませんでした。';
}
