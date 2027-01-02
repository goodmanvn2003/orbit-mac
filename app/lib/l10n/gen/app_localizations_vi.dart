import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get actionRetry => 'Thử lại';

  @override
  String get actionCancel => 'Hủy';

  @override
  String get actionBack => 'Quay lại';

  @override
  String get actionDelete => 'Xóa';

  @override
  String get actionRestore => 'Khôi phục';

  @override
  String get actionView => 'Xem';

  @override
  String get actionUndo => 'Hoàn tác';

  @override
  String get actionCreate => 'Tạo';

  @override
  String get actionRename => 'Đổi tên';

  @override
  String get actionDetails => 'Chi tiết';

  @override
  String get actionUpdate => 'Cập nhật';

  @override
  String get actionTryAgain => 'Thử lại';

  @override
  String get actionOk => 'OK';

  @override
  String get actionStartOver => 'Bắt đầu lại';

  @override
  String get actionClose => 'Đóng';

  @override
  String get commonFolder => 'Thư mục';

  @override
  String get commonFile => 'Tệp';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tệp',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thư mục',
    );
    return '$_temp0';
  }

  @override
  String get bootstrapOpeningSemantics => 'Đang mở kho của bạn';

  @override
  String get bootstrapUnlocking => 'Đang mở khóa kho của bạn';

  @override
  String get storageOpenFailureTitle => 'Orbit không thể mở bộ nhớ ứng dụng';

  @override
  String get storageOpenFailureBody => 'Hãy giải phóng một ít dung lượng hoặc khởi động lại ứng dụng rồi thử lại.';

  @override
  String get shareAddFailed => 'Không thể thêm tệp đó.';

  @override
  String get addedToTransfers => 'Đã thêm vào Truyền tải';

  @override
  String get bootstrapFailureTitle => 'Orbit không thể mở kho của bạn';

  @override
  String get bootstrapRetrySemantics => 'Thử mở lại kho';

  @override
  String get bootstrapStartOverSemantics => 'Bắt đầu lại và xóa quyền truy cập trên thiết bị';

  @override
  String get bootstrapStartOverRemoveSemantics => 'Xóa quyền truy cập trên thiết bị và bắt đầu lại';

  @override
  String get startOverTitle => 'Bắt đầu lại?';

  @override
  String get startOverDetailNoSession => 'Thao tác này xóa khóa đã lưu và dữ liệu phiên Telegram trên thiết bị này. Các tệp trong kho vẫn còn cho đến khi bạn khôi phục bằng cụm từ hoặc xóa bộ nhớ ứng dụng.';

  @override
  String get startOverDetailWithSession => 'Thao tác này xóa dữ liệu cục bộ của kho, khóa đã lưu và dữ liệu phiên Telegram trên thiết bị này. Bạn có thể khôi phục sau bằng cụm từ khôi phục.';

  @override
  String get bootstrapFailureKeyRead => 'Không thể đọc khóa kho đã lưu.';

  @override
  String get bootstrapFailureVaultRead => 'Không thể đọc các tệp của kho. Hãy thử lại.';

  @override
  String get bootstrapFailureTelegramNotReady => 'Telegram chưa sẵn sàng. Hãy thử lại.';

  @override
  String get bootstrapFailureGeneric => 'Đã xảy ra lỗi khi mở kho.';

  @override
  String get bootstrapFailureVaultFolderMissing => 'Không tìm thấy thư mục kho trên thiết bị.';

  @override
  String get bootstrapFailureResetFailed => 'Không thể đặt lại kho trên thiết bị.';

  @override
  String get bootstrapFailureVaultNotFoundTelegram => 'Không tìm thấy bản sao lưu nào cho cụm từ này trong các kênh Telegram của bạn. Hãy kiểm tra cụm từ và tài khoản Telegram rồi chạm Thử lại. Bắt đầu lại sẽ tạo một kho mới.';

  @override
  String get bootstrapFailureVaultNotFoundLocal => 'Không tìm thấy dữ liệu kho nào cho cụm từ này trên thiết bị. Nếu kho này đã được sao lưu lên Telegram, hãy chọn Bắt đầu lại, kết nối Telegram trước rồi khôi phục.';

  @override
  String get tabLibrary => 'Thư viện';

  @override
  String get tabRecent => 'Gần đây';

  @override
  String get tabSettings => 'Cài đặt';

  @override
  String updateBannerTitle(String version) {
    return 'Đã có Orbit $version';
  }

  @override
  String get updateBannerDismissTooltip => 'Bỏ qua bản cập nhật';

  @override
  String get transfersPillHint => 'Mở Truyền tải';

  @override
  String transfersPillLabel(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tệp',
    );
    return 'Đang tải lên $_temp0 · $percent%';
  }

  @override
  String get settingsAppearanceSection => 'Giao diện';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String themeFollowingPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Đang theo $_temp0 này. Chọn Sáng hoặc Tối để thay đổi.';
  }

  @override
  String get themeDarkOn => 'Orbit đang dùng màu tối.';

  @override
  String get themeLightOn => 'Orbit đang dùng màu sáng.';

  @override
  String get themeSaveFailed => 'Không thể lưu giao diện.';

  @override
  String get settingsDynamicColorTitle => 'Màu động';

  @override
  String get settingsDynamicColorSubtitle => 'Theo màu hình nền trên Android 12 trở lên.';

  @override
  String get settingsDynamicColorSemantics => 'Màu động theo hình nền';

  @override
  String get settingsLanguageSection => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Hệ thống';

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
  String get languageSaveFailed => 'Không thể lưu ngôn ngữ.';

  @override
  String get settingsSecuritySection => 'Bảo mật';

  @override
  String get recoveryPhraseTitle => 'Cụm từ khôi phục';

  @override
  String get settingsRecoveryPhraseSubtitle => 'Hiện hoặc sao chép 24 từ dùng để khôi phục kho này.';

  @override
  String get settingsLocalIndexTitle => 'Chỉ mục trên thiết bị';

  @override
  String settingsLocalIndexSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Tên, kích thước và thư mục nằm trong cơ sở dữ liệu SQLCipher được mã hóa trên $_temp0 này. Nội dung tệp luôn được niêm phong.';
  }

  @override
  String get settingsBackupSection => 'Sao lưu';

  @override
  String get settingsBackupWifiTitle => 'Chỉ Wi-Fi';

  @override
  String get settingsBackupWifiSubtitle => 'Chỉ tải lên khi có kết nối Wi-Fi.';

  @override
  String get settingsBackupWifiSemantics => 'Chỉ tải lên qua Wi-Fi';

  @override
  String get settingsBackupChargingTitle => 'Chỉ khi đang sạc';

  @override
  String get settingsBackupChargingSubtitle => 'Chỉ tải lên khi đang sạc.';

  @override
  String get settingsBackupChargingSemantics => 'Chỉ tải lên khi đang sạc';

  @override
  String get settingsBackupCameraTitle => 'Thư mục máy ảnh';

  @override
  String get settingsBackupCameraNotSet => 'Chưa đặt';

  @override
  String get settingsBackupCameraRemove => 'Gỡ';

  @override
  String get settingsTelegramBackupTitle => 'Sao lưu lên Telegram';

  @override
  String get settingsTelegramBackupSubtitle => 'Lưu tệp đã mã hóa trong kênh riêng tư của chính bạn. Vẫn dùng cụm từ khôi phục cũ.';

  @override
  String get settingsTelegramConnectedTitle => 'Đã kết nối sao lưu Telegram';

  @override
  String get settingsTelegramConnectedSubtitle => 'Các tệp đã mã hóa được lưu trong kênh Telegram riêng tư của bạn.';

  @override
  String get settingsTelegramConfirmTitle => 'Sao lưu lên Telegram?';

  @override
  String get settingsTelegramConfirmBody => 'Bạn sẽ đăng nhập bằng số điện thoại. Orbit sẽ tạo một kênh riêng tư, tải các tệp đã mã hóa lên và giữ nguyên cụm từ khôi phục.';

  @override
  String get settingsTelegramConfirmAction => 'Tiếp tục';

  @override
  String get settingsTelegramProgressTitle => 'Đang sao lưu lên Telegram';

  @override
  String get settingsTelegramProgressBody => 'Hãy để ứng dụng mở trong khi tải các tệp đã mã hóa lên.';

  @override
  String get settingsTelegramProgressPreparing => 'Đang chuẩn bị bản sao lưu...';

  @override
  String settingsTelegramProgressCount(int done, int total) {
    return '$done / $total phần đã mã hóa';
  }

  @override
  String settingsTelegramMigrateFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Không thể sao lưu lên Telegram. Kho của bạn vẫn nằm trên $_temp0 này. Hãy kiểm tra kết nối rồi thử lại.';
  }

  @override
  String get settingsDataSection => 'Dữ liệu';

  @override
  String get settingsTrashTitle => 'Thùng rác';

  @override
  String get settingsTrashSubtitle => 'Khôi phục các mục hoặc xóa vĩnh viễn.';

  @override
  String get transfersTitle => 'Truyền tải';

  @override
  String get settingsTransfersSubtitle => 'Xem các lượt tải lên, tạm dừng hoặc hủy, và kiểm tra tệp đã hoàn tất.';

  @override
  String get settingsExportTitle => 'Xuất bản đã giải mã';

  @override
  String get settingsExportSubtitleProgress => 'Đang ghi tệp vào thư mục bạn đã chọn...';

  @override
  String get settingsExportSubtitle => 'Ghi mọi tệp ở dạng không mã hóa vào thư mục bạn chọn.';

  @override
  String get settingsVaultSection => 'Kho';

  @override
  String get settingsHealthTitle => 'Tình trạng';

  @override
  String get settingsHealthSubtitle => 'Kiểm tra các phần đã lưu vẫn giải mã được.';

  @override
  String get settingsAboutSection => 'Giới thiệu';

  @override
  String get settingsUpdatesTitle => 'Cập nhật ứng dụng';

  @override
  String get settingsWhereFilesTitle => 'Tệp được lưu ở đâu';

  @override
  String settingsWhereFilesSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Kho cục bộ nằm trên $_temp0 này. Kết nối Telegram khi thiết lập hoặc trong Cài đặt để lưu tệp đã mã hóa vào kênh của riêng bạn.';
  }

  @override
  String get settingsDesignGalleryTitle => 'Bộ sưu tập thiết kế';

  @override
  String get settingsDesignGallerySubtitle => 'Màu sắc, kiểu chữ, nút, thẻ, ô và trạng thái.';

  @override
  String get settingsSourceCodeTitle => 'Mã nguồn';

  @override
  String get settingsMitTitle => 'Giấy phép MIT';

  @override
  String get settingsMitSubtitle => 'Orbit được phát hành theo giấy phép MIT. Toàn văn có trong kho mã nguồn.';

  @override
  String get settingsTelegramApiTitle => 'Telegram API';

  @override
  String get settingsTelegramApiSubtitle => 'Đăng nhập Telegram sử dụng Telegram API. Orbit không liên kết với Telegram và không được Telegram bảo trợ.';

  @override
  String get settingsSourceCopied => 'Đã sao chép liên kết mã nguồn.';

  @override
  String get folderPickerFailed => 'Không thể mở trình chọn thư mục.';

  @override
  String exportFailedCount(int exported, String path) {
    return 'Đã xuất $exported tệp vào $path.';
  }

  @override
  String exportFailedPartial(int exported, int failed) {
    return 'Đã xuất $exported tệp. Không thể ghi $failed tệp.';
  }

  @override
  String get exportVaultFailed => 'Không thể xuất kho.';

  @override
  String get cameraFolderSaveFailed => 'Không thể lưu thư mục máy ảnh.';

  @override
  String get updateStatusCheck => 'Kiểm tra bản cập nhật';

  @override
  String get updateStatusChecking => 'Đang kiểm tra...';

  @override
  String get updateStatusUpToDate => 'Bạn đang dùng phiên bản mới nhất';

  @override
  String get updateStatusAvailableGeneric => 'Có bản cập nhật';

  @override
  String updateStatusAvailableVersion(String version) {
    return 'Đã có bản cập nhật $version';
  }

  @override
  String get updateStatusDownloading => 'Đang tải bản cập nhật...';

  @override
  String get updateStatusDownloaded => 'Đã tải bản cập nhật';

  @override
  String get updateStatusAwaitingPermission => 'Cho phép cài đặt ứng dụng để tiếp tục';

  @override
  String get updateStatusInstalling => 'Đang mở trình cài đặt...';

  @override
  String get updateStatusError => 'Không thể kiểm tra bản cập nhật. Chạm để thử lại.';

  @override
  String get updateSheetTitle => 'Cập nhật Orbit';

  @override
  String get updateWhatsNew => 'Có gì mới';

  @override
  String get updateHighlightsFallback => 'Sửa lỗi và cải thiện hiệu năng.';

  @override
  String updateVersionOnly(String version) {
    return 'Phiên bản $version';
  }

  @override
  String updateVersionFrom(String current, String version) {
    return 'Phiên bản $current → $version';
  }

  @override
  String get updateChecking => 'Đang kiểm tra bản cập nhật...';

  @override
  String get updateUpToDate => 'Bạn đang dùng phiên bản mới nhất.';

  @override
  String get updateCheckFailed => 'Không thể kiểm tra bản cập nhật.';

  @override
  String get updateCheckPrompt => 'Kiểm tra bản phát hành Orbit mới nhất.';

  @override
  String get updateReadyToInstall => 'Bản cập nhật đã sẵn sàng để cài đặt.';

  @override
  String get updateInstall => 'Cài đặt';

  @override
  String get updatePermissionMessage => 'Hãy cho phép Orbit cài đặt ứng dụng ở màn hình tiếp theo rồi quay lại đây. Quá trình cài đặt sẽ tự động tiếp tục.';

  @override
  String get updatePermissionSettings => 'Mở cài đặt quyền';

  @override
  String get updateInstalling => 'Đang mở trình cài đặt hệ thống...';

  @override
  String get updateErrorFallback => 'Không thể cập nhật Orbit.';

  @override
  String updateDownloading(String received) {
    return 'Đang tải xuống... $received';
  }

  @override
  String updateDownloadProgress(int percent, String received, String total) {
    return '$percent% · $received / $total';
  }

  @override
  String get recoveryNoKey => 'Không có khóa kho nào được lưu trên thiết bị này.';

  @override
  String get recoveryReadFailed => 'Không thể đọc khóa kho. Hãy thử lại.';

  @override
  String get recoveryReading => 'Đang đọc...';

  @override
  String get recoveryConfirmReason => 'hiển thị cụm từ khôi phục của bạn';

  @override
  String get recoveryNotConfirmed => 'Orbit không thể xác nhận đó là bạn nên cụm từ vẫn được ẩn.';

  @override
  String get recoveryShowButton => 'Hiện cụm từ khôi phục';

  @override
  String recoveryNeedWords(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'thiết bị',
        'pc': 'thiết bị',
        'other': 'điện thoại',
      },
    );
    return 'Bạn cần những từ này để mở kho trên $_temp0 khác. Orbit không thể đặt lại chúng cho bạn.';
  }

  @override
  String get recoveryCopied => 'Đã sao chép cụm từ khôi phục';

  @override
  String get recoveryCopy => 'Sao chép cụm từ khôi phục';

  @override
  String get recoveryHide => 'Ẩn cụm từ khôi phục';

  @override
  String get recoveryWarning => 'Bất kỳ ai có 24 từ này đều đọc được kho của bạn. Hãy giữ kín và đừng bao giờ chia sẻ chúng.';

  @override
  String get onboardingCreateFailed => 'Không thể tạo kho. Hãy thử lại.';

  @override
  String get vaultLocationMessage => 'Chọn nơi Orbit lưu các tệp kho đã mã hóa của bạn.';

  @override
  String get vaultLocationChoose => 'Dùng thư mục này';

  @override
  String get onboardingPhraseReadFailed => 'Không thể đọc cụm từ đó. Hãy thử lại.';

  @override
  String get onboardingSaveKeyFailed => 'Không thể lưu khóa kho. Hãy thử lại.';

  @override
  String get restoreErrorWrongWordCount => 'Cụm từ khôi phục có 24 từ. Hãy kiểm tra số từ rồi thử lại.';

  @override
  String get restoreErrorUnknownWord => 'Có một từ không nằm trong danh sách từ khôi phục.';

  @override
  String get restoreErrorBadChecksum => 'Những từ đó không tạo thành cụm từ khôi phục hợp lệ.';

  @override
  String get welcomeTagline => 'Lưu tệp riêng tư trong chính tài khoản Telegram của bạn. Mọi thứ luôn được mã hóa.';

  @override
  String get welcomeNoAccount => 'Không cần tài khoản Orbit. Không có máy chủ Orbit.';

  @override
  String get welcomeCreateVault => 'Tạo kho';

  @override
  String get welcomeCreatingVault => 'Đang tạo kho...';

  @override
  String get welcomeRestoreVault => 'Khôi phục kho';

  @override
  String get welcomeTelegramSignIn => 'Đăng nhập bằng Telegram';

  @override
  String get restoreBackTooltip => 'Quay lại màn hình chào mừng';

  @override
  String get restoreTitle => 'Khôi phục kho';

  @override
  String get restoreSubtitle => 'Nhập cụm từ khôi phục gồm 24 từ bạn đã lưu khi tạo kho này.';

  @override
  String get restorePhraseHelper => '24 từ, cách nhau bằng dấu cách.';

  @override
  String get restoringVault => 'Đang khôi phục kho...';

  @override
  String get restoreTelegramConnectedDetail => 'Đã kết nối tài khoản Telegram. Hãy khôi phục để mở kho của bạn.';

  @override
  String get restoreTelegramConnectDetail => 'Kho được lưu trong kênh Telegram? Hãy kết nối đúng tài khoản đó trước rồi nhập cụm từ.';

  @override
  String get restoreTelegramConnected => 'Đã kết nối Telegram';

  @override
  String get restoreTelegramConnect => 'Kết nối tài khoản Telegram';

  @override
  String get telegramConfirmTitle => 'Bạn đã kết nối';

  @override
  String get telegramCreateVault => 'Tạo kho mới';

  @override
  String get telegramCreatingVault => 'Đang tạo kho...';

  @override
  String get telegramCreateVaultHelper => 'Bắt đầu từ đầu.';

  @override
  String get telegramRestoreExisting => 'Khôi phục kho hiện có';

  @override
  String get telegramRestoreExistingHelper => 'Dùng cụm từ khôi phục 24 từ của bạn.';

  @override
  String get telegramFilledFromClipboard => 'Đã điền từ bảng nhớ tạm.';

  @override
  String get telegramBrowserFailed => 'Không thể mở trình duyệt. Hãy truy cập my.telegram.org/apps';

  @override
  String get telegramCouldNotContinue => 'Không thể kết nối với Telegram. Hãy thử lại.';

  @override
  String get telegramEnterApiId => 'Nhập API ID hợp lệ.';

  @override
  String get telegramEnterApiHash => 'Nhập API hash của bạn.';

  @override
  String get telegramMissingCredentials => 'Không thể bắt đầu đăng nhập. Hãy thử lại.';

  @override
  String get telegramSaveCredentialsFailed => 'Không thể lưu thông tin đăng nhập Telegram. Hãy thử lại.';

  @override
  String get telegramEnterPhone => 'Nhập số điện thoại của bạn.';

  @override
  String get telegramEnterCode => 'Nhập mã Telegram đã gửi.';

  @override
  String get telegramCodeResent => 'Đã gửi lại mã. Hãy kiểm tra Telegram.';

  @override
  String get telegramEnterPassword => 'Nhập mật khẩu của bạn.';

  @override
  String get telegramOtherDeviceTitle => 'Đăng nhập bằng cách khác';

  @override
  String get telegramOtherDeviceMessage => 'Chưa hỗ trợ đăng nhập bằng mã QR. Hãy quay lại và đăng nhập bằng mã gửi đến điện thoại.';

  @override
  String get telegramRegistrationTitle => 'Cần đăng ký';

  @override
  String get telegramRegistrationMessage => 'Telegram yêu cầu đăng ký số này. Phiên bản này không thể hoàn tất đăng ký. Hãy quay lại và thử số khác.';

  @override
  String get telegramFinishingSignIn => 'Đang hoàn tất đăng nhập...';

  @override
  String get telegramSignInEndedTitle => 'Phiên đăng nhập Telegram đã kết thúc';

  @override
  String get telegramSignInEndedMessage => 'Lần đăng nhập này đã kết thúc. Hãy quay lại và thử lại.';

  @override
  String get telegramConnecting => 'Đang kết nối với Telegram...';

  @override
  String get telegramCredentialsSubtitle => 'Nhập thông tin ứng dụng Telegram của riêng bạn để tiếp tục.';

  @override
  String get telegramLegalDisclosure => 'Orbit không liên kết với Telegram.';

  @override
  String get telegramOpenApiPage => 'Mở my.telegram.org';

  @override
  String get telegramApiSteps => '1. Đăng nhập trong trình duyệt.\n2. Mở API development tools và tạo một ứng dụng.\n3. Sao chép API ID, rồi đến API hash. Orbit sẽ điền vào các ô khi bạn quay lại.';

  @override
  String get telegramApiIdLabel => 'API ID';

  @override
  String get telegramApiHashLabel => 'API Hash';

  @override
  String get telegramApiFreeNote => 'Lấy miễn phí tại my.telegram.org cho ứng dụng của riêng bạn';

  @override
  String get telegramContinue => 'Tiếp tục';

  @override
  String get telegramPhoneTitle => 'Nhập số điện thoại của bạn';

  @override
  String get telegramPhoneSubtitle => 'Telegram sẽ gửi mã đến số này.';

  @override
  String get telegramPhoneLabel => 'Số điện thoại';

  @override
  String get telegramCountryCode => 'Mã quốc gia';

  @override
  String get telegramCountrySearch => 'Tìm quốc gia hoặc mã';

  @override
  String get telegramSendCode => 'Gửi mã';

  @override
  String get telegramCodeTitle => 'Nhập mã';

  @override
  String get telegramCodeSubtitle => 'Nhập mã Telegram đã gửi cho bạn.';

  @override
  String get telegramCodeLabel => 'Mã';

  @override
  String get telegramResendCode => 'Gửi lại mã';

  @override
  String get telegramVerifyCode => 'Xác minh mã';

  @override
  String get telegramPasswordTitle => 'Nhập mật khẩu của bạn';

  @override
  String get telegramPasswordSubtitle => 'Tài khoản của bạn có mật khẩu xác minh hai bước.';

  @override
  String telegramPasswordHint(String hint) {
    return 'Gợi ý: $hint';
  }

  @override
  String get telegramPasswordLabel => 'Mật khẩu';

  @override
  String get telegramSignInButton => 'Đăng nhập';

  @override
  String get telegramConnectingButton => 'Đang kết nối...';

  @override
  String get libraryImportTooltip => 'Nhập tệp';

  @override
  String get libraryImport => 'Nhập';

  @override
  String get libraryLoadMoreFailed => 'Không thể tải thêm. Chạm để thử lại.';

  @override
  String get libraryOptionsTooltip => 'Tùy chọn thư viện';

  @override
  String get libraryNewFolder => 'Thư mục mới';

  @override
  String get libraryRewindThisFolder => 'Quay ngược thư mục này';

  @override
  String get librarySearchTooltip => 'Tìm kiếm';

  @override
  String get librarySearchPlaceholder => 'Tìm tệp';

  @override
  String libraryEncryptedOnPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Đã mã hóa trên $_temp0 này';
  }

  @override
  String libraryEncryptedSemantics(String device, String files, String folders) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Đã mã hóa trên $_temp0 này, $files, $folders. Mở Tình trạng.';
  }

  @override
  String libraryCategorySemantics(String label, String count, String page) {
    return '$label, $count. Mở trang $page.';
  }

  @override
  String get homeCategoriesTitle => 'Danh mục';

  @override
  String get homeViewAll => 'Xem tất cả';

  @override
  String get homeCategoryApps => 'Ứng dụng';

  @override
  String get homeCollectionsTitle => 'Bộ sưu tập';

  @override
  String get homeSafeFolder => 'Thư mục an toàn';

  @override
  String get homeSafeFolderSoon => 'Thư mục an toàn sắp ra mắt';

  @override
  String get libraryShowListTooltip => 'Hiện dạng danh sách';

  @override
  String get libraryShowGridTooltip => 'Hiện dạng lưới';

  @override
  String get libraryVaultOpenFailed => 'Không thể mở kho đã lưu.';

  @override
  String get libraryLoadFailed => 'Không thể tải thư viện.';

  @override
  String get libraryEmptyTitle => 'Chưa có gì ở đây';

  @override
  String libraryEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Chạm Nhập để thêm tệp. Tệp được mã hóa trên $_temp0 này trước khi lưu, nên thư mục của bạn luôn riêng tư trên thiết bị này.';
  }

  @override
  String libraryMoreActionsTooltip(String name) {
    return 'Thao tác khác cho $name';
  }

  @override
  String get librarySaveCopy => 'Lưu bản sao';

  @override
  String get libraryRenameNameLabel => 'Tên';

  @override
  String get libraryRenamed => 'Đã đổi tên.';

  @override
  String get libraryRenameFailed => 'Không thể đổi tên mục đó.';

  @override
  String get librarySaveCopyDialogTitle => 'Lưu bản sao vào';

  @override
  String librarySaved(String name) {
    return 'Đã lưu $name.';
  }

  @override
  String get librarySaveFailed => 'Không thể lưu tệp đó.';

  @override
  String get libraryFilePickerFailed => 'Không thể mở trình chọn tệp.';

  @override
  String get libraryCouldNotReadFile => 'Không thể đọc tệp đó.';

  @override
  String libraryAddedFiles(int added) {
    return 'Đã thêm $added tệp vào Truyền tải';
  }

  @override
  String libraryAddedSomeFiles(int added, int total) {
    return 'Đã thêm $added / $total tệp vào Truyền tải';
  }

  @override
  String get libraryFolderNameLabel => 'Tên thư mục';

  @override
  String get libraryFolderCreated => 'Đã tạo thư mục.';

  @override
  String get libraryFolderCreateFailed => 'Không thể tạo thư mục.';

  @override
  String get movedToTrash => 'Đã chuyển vào Thùng rác.';

  @override
  String get libraryDeleteFailed => 'Không thể xóa mục đó.';

  @override
  String libraryRestored(String name) {
    return 'Đã khôi phục $name.';
  }

  @override
  String get libraryRestoreFailed => 'Không thể khôi phục mục đó.';

  @override
  String get detailsType => 'Loại';

  @override
  String get detailsSize => 'Kích thước';

  @override
  String get detailsLocation => 'Vị trí';

  @override
  String get detailsModified => 'Đã sửa';

  @override
  String get detailsStored => 'Lưu trữ';

  @override
  String get detailsEncryptedBeforeStorage => 'Được mã hóa trước khi lưu';

  @override
  String detailsFileType(String type) {
    return 'Tệp $type';
  }

  @override
  String get categoryLoadFailedTitle => 'Không thể tải tệp';

  @override
  String categoryLoadFailedBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Không thể đọc thư viện trên $_temp0 này. Hãy thử lại.';
  }

  @override
  String get categoryBackToLibrary => 'Quay lại thư viện';

  @override
  String get categoryEmptyBody => 'Các tệp thuộc danh mục này trong mọi thư mục sẽ hiện ở đây, mới nhất trước.';

  @override
  String get categoryEmptyImages => 'Chưa có hình ảnh';

  @override
  String get categoryEmptyVideos => 'Chưa có video';

  @override
  String get categoryEmptyAudio => 'Chưa có âm thanh';

  @override
  String get categoryEmptyDocuments => 'Chưa có tài liệu';

  @override
  String get categoryEmptyOther => 'Chưa có tệp khác';

  @override
  String get categoryEmptyAll => 'Chưa có tệp';

  @override
  String get categoryToday => 'Hôm nay';

  @override
  String get categoryYesterday => 'Hôm qua';

  @override
  String get recentEarlier => 'Trước đó';

  @override
  String daysAgo(int days) {
    return '$days ngày trước';
  }

  @override
  String get monthJan => 'Thg 1';

  @override
  String get monthFeb => 'Thg 2';

  @override
  String get monthMar => 'Thg 3';

  @override
  String get monthApr => 'Thg 4';

  @override
  String get monthMay => 'Thg 5';

  @override
  String get monthJun => 'Thg 6';

  @override
  String get monthJul => 'Thg 7';

  @override
  String get monthAug => 'Thg 8';

  @override
  String get monthSep => 'Thg 9';

  @override
  String get monthOct => 'Thg 10';

  @override
  String get monthNov => 'Thg 11';

  @override
  String get monthDec => 'Thg 12';

  @override
  String get weekdayMonShort => 'T2';

  @override
  String get weekdayTueShort => 'T3';

  @override
  String get weekdayWedShort => 'T4';

  @override
  String get weekdayThuShort => 'T5';

  @override
  String get weekdayFriShort => 'T6';

  @override
  String get weekdaySatShort => 'T7';

  @override
  String get weekdaySunShort => 'CN';

  @override
  String get recentLoadFailed => 'Không thể tải tệp gần đây.';

  @override
  String get recentEmptyTitle => 'Không có tệp gần đây';

  @override
  String get recentEmptyBody => 'Mọi tệp bạn nhập vào bất kỳ thư mục nào đều hiện ở đây, mới nhất trước.';

  @override
  String get recentBrowseLibrary => 'Duyệt thư viện';

  @override
  String get searchHint => 'Tìm theo tên';

  @override
  String get searchClearTooltip => 'Xóa tìm kiếm';

  @override
  String get searchEmptyTitle => 'Tìm trong kho của bạn';

  @override
  String searchEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Nhập tên để tìm. Việc tìm kiếm chỉ diễn ra trên $_temp0 này.';
  }

  @override
  String get searchRecent => 'Tìm kiếm gần đây';

  @override
  String get searchSuggestionsTitle => 'Có thể bạn đang tìm';

  @override
  String get searchFiltersTitle => 'Bộ lọc';

  @override
  String get searchByNameOnly => 'Chỉ tìm theo tên';

  @override
  String get utilitiesTitle => 'Tiện ích';

  @override
  String get searchFailedTitle => 'Không thể tìm kiếm.';

  @override
  String get searchFailedBody => 'Hãy thử lại sau giây lát.';

  @override
  String get searchNoMatchesTitle => 'Không có kết quả.';

  @override
  String get searchNoMatchesBody => 'Hãy thử từ ngắn hơn hoặc tên khác.';

  @override
  String get trashLoadFailed => 'Không thể tải Thùng rác.';

  @override
  String get trashEmptyTitle => 'Thùng rác trống.';

  @override
  String get trashEmptyBody => 'Tệp đã xóa nằm ở đây cho đến khi bạn khôi phục hoặc xóa vĩnh viễn.';

  @override
  String get trashPurge => 'Xóa hẳn';

  @override
  String get trashDeleteConfirmTitle => 'Xóa vĩnh viễn?';

  @override
  String get deleteConfirmTitle => 'Chuyển vào Thùng rác?';

  @override
  String get deleteConfirmAction => 'Chuyển vào Thùng rác';

  @override
  String deleteConfirmSingleBody(String name) {
    return '$name sẽ được chuyển vào Thùng rác. Bạn có thể khôi phục sau.';
  }

  @override
  String deleteConfirmManyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục sẽ được chuyển vào Thùng rác. Bạn có thể khôi phục sau.',
    );
    return '$_temp0';
  }

  @override
  String get exportConfirmTitle => 'Xuất tệp đã giải mã?';

  @override
  String get exportConfirmBody => 'Mọi tệp sẽ được ghi ở dạng không mã hóa vào thư mục bạn chọn. Bản đã giải mã đó nằm ngoài kho cho đến khi bạn xóa.';

  @override
  String get exportConfirmAction => 'Chọn thư mục';

  @override
  String get cameraFolderRemoveConfirmTitle => 'Gỡ thư mục máy ảnh?';

  @override
  String cameraFolderRemoveConfirmBody(String path) {
    return '$path sẽ không còn tự động nhập nữa.';
  }

  @override
  String get cancelUploadConfirmTitle => 'Hủy tải lên?';

  @override
  String cancelUploadConfirmBody(String name) {
    return '$name sẽ ngừng tải lên và dữ liệu chưa truyền xong sẽ bị bỏ.';
  }

  @override
  String trashDeleteConfirmBody(String name) {
    return '$name và mọi thứ bên trong sẽ bị xóa. Không thể hoàn tác thao tác này.';
  }

  @override
  String trashDeleted(String name) {
    return 'Đã xóa $name.';
  }

  @override
  String get trashPurgeFailed => 'Không thể xóa hẳn mục đó.';

  @override
  String get rewindTitle => 'Quay ngược';

  @override
  String get rewindLoadFailed => 'Không thể tải lịch sử.';

  @override
  String get rewindEmptyTitle => 'Chưa có lịch sử.';

  @override
  String get rewindEmptyBody => 'Các thay đổi đối với thư mục này sẽ hiện ở đây khi bạn thực hiện.';

  @override
  String get rewindNothingAtTime => 'Thư mục này không có gì tại thời điểm đó.';

  @override
  String get rewindRestoreName => 'Khôi phục tên';

  @override
  String get rewindDeleted => 'Đã xóa';

  @override
  String rewindRenamedTo(String name) {
    return 'Đã đổi tên thành $name.';
  }

  @override
  String get rewindRenameFailed => 'Không thể đổi tên mục đó.';

  @override
  String get healthRepairNone => 'Không thể sửa phần nào. Dữ liệu dự phòng có thể bị thiếu hoặc hỏng.';

  @override
  String get healthRepairedOne => 'Đã sửa 1 phần từ dữ liệu dự phòng.';

  @override
  String healthRepairedMany(int count) {
    return 'Đã sửa $count phần từ dữ liệu dự phòng.';
  }

  @override
  String get healthRepairFailed => 'Không thể hoàn tất việc sửa. Hãy thử lại.';

  @override
  String get healthUnknownFile => 'Tệp không xác định';

  @override
  String get healthScanningButton => 'Đang quét...';

  @override
  String get healthScanAgain => 'Quét lại';

  @override
  String get healthPartsChecked => 'Phần đã kiểm tra';

  @override
  String get healthMissing => 'Bị thiếu';

  @override
  String get healthUnreadable => 'Không đọc được';

  @override
  String get healthMissingStatus => 'Bị thiếu';

  @override
  String get healthUnreadableStatus => 'Không đọc được';

  @override
  String get healthIssuesSection => 'Sự cố';

  @override
  String get healthParityInfo => 'Orbit lưu dữ liệu dự phòng cho các tệp gồm nhiều phần. Khi sửa, phần bị thiếu được dựng lại từ các phần còn lại và dữ liệu dự phòng. Nếu thiếu dữ liệu dự phòng hoặc mất quá nhiều phần, Orbit sẽ báo và không thay đổi gì.';

  @override
  String get healthRepairing => 'Đang sửa...';

  @override
  String get healthRepairButton => 'Sửa các phần bị thiếu';

  @override
  String get healthStatusFailed => 'Không thể hoàn tất quét. Hãy thử lại.';

  @override
  String get healthStatusChecking => 'Đang kiểm tra các phần đã lưu...';

  @override
  String get healthStatusNotChecked => 'Chưa kiểm tra.';

  @override
  String get healthStatusNothingToCheck => 'Chưa có gì để kiểm tra.';

  @override
  String get healthStatusAllIntact => 'Mọi phần đã kiểm tra đều nguyên vẹn.';

  @override
  String get healthStatusOneNeedsAttention => '1 phần cần chú ý.';

  @override
  String healthStatusManyNeedAttention(int count) {
    return '$count phần cần chú ý.';
  }

  @override
  String get healthLastCheckedReading => 'Chỉ đọc dữ liệu mã hóa trên thiết bị.';

  @override
  String get healthLastCheckedImportThenScan => 'Hãy nhập một tệp rồi quét lại.';

  @override
  String healthLastChecked(String time) {
    return 'Kiểm tra lần cuối $time';
  }

  @override
  String get healthRingSemanticsNoParts => 'Tình trạng kho, chưa kiểm tra phần nào';

  @override
  String healthRingSemanticsPercent(int percent) {
    return 'Tình trạng kho, đã xác minh $percent phần trăm';
  }

  @override
  String get healthVerified => 'đã xác minh';

  @override
  String healthPartStatus(int number, String status) {
    return 'Phần $number · $status';
  }

  @override
  String healthPartStatusWithDetail(int number, String status, String detail) {
    return 'Phần $number · $status · $detail';
  }

  @override
  String get viewerOpenFailed => 'Không thể mở tệp này.';

  @override
  String get viewerOpeningFile => 'Đang mở tệp';

  @override
  String get viewerShowImageFailed => 'Không thể hiện hình ảnh này.';

  @override
  String get viewerReadFileFailed => 'Không thể đọc tệp này.';

  @override
  String get viewerBinaryTooBigTitle => 'Tệp này quá lớn để xem trước';

  @override
  String viewerBinaryTooBigBody(String size) {
    return 'Đây là tệp nhị phân ($size) nên không có nội dung đọc được để hiển thị. Hãy lưu bản sao để mở bằng ứng dụng khác.';
  }

  @override
  String get viewerReadingDocument => 'Đang đọc tài liệu';

  @override
  String get viewerPreviousImage => 'Hình trước';

  @override
  String get viewerNextImage => 'Hình sau';

  @override
  String get viewerDoubleTapZoom => 'Chạm hai lần để thu phóng';

  @override
  String get viewerResetZoom => 'Đặt lại thu phóng';

  @override
  String viewerPageIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String viewerPageSemantics(int current, int total, String name) {
    return 'Hình $current trên $total, $name';
  }

  @override
  String get viewerDeleteFailed => 'Không thể xóa tệp đó.';

  @override
  String get viewerRestoreFailed => 'Không thể khôi phục tệp đó.';

  @override
  String transfersActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang chạy',
    );
    return '$_temp0';
  }

  @override
  String get transfersLoadFailed => 'Không thể tải danh sách truyền tải.';

  @override
  String get transfersEmptyTitle => 'Không có gì đang truyền';

  @override
  String get transfersEmptyBody => 'Các tệp bạn nhập sẽ hiện ở đây. Việc tải lên chạy khi Orbit đang mở và vẫn giữ tiến độ nếu bạn rời màn hình này.';

  @override
  String get transfersBrowseLibrary => 'Duyệt thư viện';

  @override
  String get transfersActionUnavailable => 'Hiện không thể thực hiện thao tác đó.';

  @override
  String get transfersCompletedSection => 'Đã hoàn tất';

  @override
  String get transfersPreparing => 'Đang chuẩn bị';

  @override
  String get transfersStateUploading => 'Đang tải lên';

  @override
  String get transfersStateWaiting => 'Đang chờ';

  @override
  String get transfersStatePaused => 'Đã tạm dừng';

  @override
  String get transfersStateFailed => 'Thất bại';

  @override
  String get transfersStateComplete => 'Hoàn tất';

  @override
  String get transfersStateCancelled => 'Đã hủy';

  @override
  String get transfersEstimating => 'Đang ước tính';

  @override
  String transfersSpeedLeft(String speed, String eta) {
    return '$speed · còn $eta';
  }

  @override
  String transfersPartsProgress(int done, int total) {
    return '$done / $total phần';
  }

  @override
  String transfersBytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get transfersPausing => 'Đang tạm dừng…';

  @override
  String get transfersResuming => 'Đang tiếp tục…';

  @override
  String get transfersCancelling => 'Đang hủy…';

  @override
  String get transfersRetrying => 'Đang thử lại…';

  @override
  String get transfersPrioritizing => 'Đang ưu tiên…';

  @override
  String get transferPause => 'Tạm dừng';

  @override
  String get transferResume => 'Tiếp tục';

  @override
  String get transferPrioritize => 'Ưu tiên';

  @override
  String transferCancelSemantics(String name) {
    return 'Hủy tải lên $name';
  }

  @override
  String transferPauseSemantics(String name) {
    return 'Tạm dừng tải lên $name';
  }

  @override
  String transferPrioritizeSemantics(String name) {
    return 'Ưu tiên tải lên $name';
  }

  @override
  String transferResumeSemantics(String name) {
    return 'Tiếp tục tải lên $name';
  }

  @override
  String transferRetrySemantics(String name) {
    return 'Thử tải lên lại $name';
  }

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterImages => 'Hình ảnh';

  @override
  String get filterVideos => 'Video';

  @override
  String get filterAudio => 'Âm thanh';

  @override
  String get filterDocuments => 'Tài liệu';

  @override
  String get filterOther => 'Khác';

  @override
  String get settingsOcrTitle => 'OCR trên thiết bị';

  @override
  String settingsOcrSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Nhận dạng văn bản trong ảnh và PDF trên $_temp0 này. Văn bản và thẻ nằm trong cơ sở dữ liệu mã hóa của bạn, không có gì được gửi đến máy chủ.';
  }

  @override
  String get settingsOcrSemantics => 'OCR trên thiết bị';

  @override
  String get settingsOcrSaveFailed => 'Không thể lưu cài đặt OCR.';

  @override
  String get settingsResilienceSection => 'Khả năng phục hồi';

  @override
  String get settingsResilientTitle => 'Chế độ phục hồi';

  @override
  String get settingsResilientSubtitle => 'Lưu các mảnh dữ liệu dự phòng đã mã hóa trong kênh Telegram riêng tư thứ hai để có thể dựng lại phần bị thiếu. Chỉ dành cho kho sao lưu trên Telegram. Hãy mở lại kho để áp dụng.';

  @override
  String get settingsResilientSemantics => 'Chế độ phục hồi';

  @override
  String get settingsResilientSaveFailed => 'Không thể lưu cài đặt Chế độ phục hồi.';

  @override
  String get viewerOcrTooltip => 'Nhận dạng văn bản';

  @override
  String get ocrSheetTitle => 'OCR trên thiết bị';

  @override
  String ocrNotice(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Chạy trên $_temp0 này. Văn bản nhận dạng và thẻ nằm trong cơ sở dữ liệu mã hóa của kho.';
  }

  @override
  String get ocrScanning => 'Đang đọc văn bản trên thiết bị này...';

  @override
  String get ocrUnavailable => 'Thiết bị này không hỗ trợ OCR trên thiết bị.';

  @override
  String get ocrFailed => 'Không thể đọc văn bản từ tệp này.';

  @override
  String get ocrEmpty => 'Không tìm thấy văn bản trong tệp này.';

  @override
  String get ocrBusy => 'OCR đang chạy.';

  @override
  String get ocrRecognizedText => 'Văn bản nhận dạng';

  @override
  String get ocrTagsLabel => 'Thẻ';

  @override
  String get ocrTagFieldHint => 'Thêm một thẻ';

  @override
  String get ocrTagAddTooltip => 'Thêm thẻ';

  @override
  String ocrRemoveTagSemantics(String tag) {
    return 'Gỡ thẻ $tag';
  }

  @override
  String get ocrScanAgain => 'Quét lại';

  @override
  String ocrSaveFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Không thể lưu thẻ trên $_temp0 này.';
  }

  @override
  String get ocrSave => 'Lưu';

  @override
  String ocrSaved(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Đã lưu trên $_temp0 này.';
  }

  @override
  String get actionMove => 'Di chuyển';

  @override
  String get actionCopy => 'Sao chép';

  @override
  String get actionShare => 'Chia sẻ';

  @override
  String get actionOpen => 'Mở';

  @override
  String get actionOpenWith => 'Mở bằng';

  @override
  String get actionHistory => 'Lịch sử';

  @override
  String get actionFavorite => 'Yêu thích';

  @override
  String get actionHide => 'Lưu trữ';

  @override
  String get actionCompress => 'Nén';

  @override
  String get actionSelectAll => 'Chọn tất cả';

  @override
  String get actionClearAll => 'Xóa tất cả';

  @override
  String get actionCloseSelection => 'Đóng lựa chọn';

  @override
  String get actionUnlock => 'Mở khóa';

  @override
  String get actionGo => 'Đi';

  @override
  String get actionDone => 'Xong';

  @override
  String get actionClear => 'Xóa';

  @override
  String selectionCount(int count) {
    return 'Đã chọn $count';
  }

  @override
  String commonVaultPath(String path) {
    return 'Kho / $path';
  }

  @override
  String libraryLocationPath(String path) {
    return 'Thư viện / $path';
  }

  @override
  String get detailsCreated => 'Đã tạo';

  @override
  String get sidebarQuickAccess => 'TRUY CẬP NHANH';

  @override
  String get favoritesTitle => 'Yêu thích';

  @override
  String get sidebarCategories => 'Danh mục';

  @override
  String get hiddenItemsTitle => 'Mục lưu trữ';

  @override
  String get storageTitle => 'Dung lượng';

  @override
  String get sidebarRecentFolders => 'Thư mục gần đây';

  @override
  String hiddenItemShown(String name) {
    return '$name đã trở lại thư viện.';
  }

  @override
  String get hiddenUnhideFailed => 'Không thể khôi phục mục đó từ Mục lưu trữ.';

  @override
  String get hiddenEmptyTitle => 'Mục lưu trữ trống';

  @override
  String get hiddenEmptyBody => 'Các mục bạn chuyển từ thư viện vào Mục lưu trữ sẽ hiện ở đây.';

  @override
  String get favoritesEmptyTitle => 'Chưa có mục yêu thích';

  @override
  String get favoritesEmptyBody => 'Gắn sao cho tệp và thư mục để tìm thấy chúng ở đây.';

  @override
  String get hiddenUnhideButton => 'Bỏ lưu trữ';

  @override
  String get hiddenItemSubtitle => 'Đã lưu trữ';

  @override
  String get libraryHideFromLibrary => 'Chuyển vào Mục lưu trữ';

  @override
  String get historyOpFolderCreated => 'Đã tạo thư mục';

  @override
  String get historyOpVersionAdded => 'Đã thêm phiên bản';

  @override
  String get historyOpFileAdded => 'Đã thêm tệp';

  @override
  String historyOpAdded(String name) {
    return 'Đã thêm $name';
  }

  @override
  String get historyOpRenamed => 'Đã đổi tên';

  @override
  String historyOpRenamedTo(String name) {
    return 'Đã đổi tên thành $name';
  }

  @override
  String get historyOpMoved => 'Đã di chuyển';

  @override
  String get historyOpMovedToTrashLower => 'Đã chuyển vào thùng rác';

  @override
  String get historyOpMovedToTrash => 'Đã chuyển vào Thùng rác';

  @override
  String get historyOpRestored => 'Đã khôi phục';

  @override
  String get historyOpRestoredFromTrash => 'Đã khôi phục từ Thùng rác';

  @override
  String get historyOpPermanentlyDeleted => 'Đã xóa vĩnh viễn';

  @override
  String get historyOpDeletedPermanently => 'Đã xóa vĩnh viễn';

  @override
  String get historyOpCreatedFolder => 'Đã tạo thư mục';

  @override
  String get historyOpImportedFile => 'Đã nhập tệp';

  @override
  String get historyLoadFailedTitle => 'Không thể tải lịch sử';

  @override
  String get historyEmptyTitle => 'Chưa có lịch sử';

  @override
  String get historyEmptyBody => 'Các thay đổi đối với mục này sẽ hiện ở đây.';

  @override
  String get favoriteRemove => 'Xóa khỏi mục yêu thích';

  @override
  String get favoriteAdd => 'Thêm vào mục yêu thích';

  @override
  String get favoriteRemoveShort => 'Bỏ yêu thích';

  @override
  String get libraryBrowseArchive => 'Duyệt tệp nén';

  @override
  String get batchRenameTitle => 'Đổi tên hàng loạt';

  @override
  String batchSelected(int count) {
    return 'Đã chọn $count mục';
  }

  @override
  String get batchPrefixLabel => 'Tiền tố';

  @override
  String get batchSuffixLabel => 'Hậu tố';

  @override
  String get batchAddNumbering => 'Thêm số thứ tự';

  @override
  String get batchStartAtLabel => 'Bắt đầu từ';

  @override
  String batchRenamedMany(int count) {
    return 'Đã đổi tên $count mục.';
  }

  @override
  String get batchRenameFailed => 'Không thể đổi tên các mục đó.';

  @override
  String movedCountToTrash(int count) {
    return 'Đã chuyển $count mục vào Thùng rác.';
  }

  @override
  String restoredCountItems(int count) {
    return 'Đã khôi phục $count mục.';
  }

  @override
  String get hiddenFromLibrary => 'Đã chuyển vào Mục lưu trữ.';

  @override
  String hiddenCountItems(int count) {
    return 'Đã chuyển $count mục vào Mục lưu trữ.';
  }

  @override
  String get libraryHideFailed => 'Không thể chuyển mục đó vào Mục lưu trữ.';

  @override
  String get favoriteAdded => 'Đã thêm vào mục yêu thích.';

  @override
  String get favoriteRemoved => 'Đã xóa khỏi mục yêu thích.';

  @override
  String get favoriteUpdateFailed => 'Không thể cập nhật mục yêu thích.';

  @override
  String get shareOutsideTitle => 'Chia sẻ ra ngoài Orbit?';

  @override
  String shareCountTitle(int count) {
    return 'Chia sẻ $count tệp?';
  }

  @override
  String shareCountOutsideTitle(int count) {
    return 'Chia sẻ $count tệp ra ngoài Orbit?';
  }

  @override
  String get openOutsideTitle => 'Mở bên ngoài Orbit?';

  @override
  String get outboundConfirmBody => 'Orbit sẽ giải mã một bản sao không mã hóa vào thư mục tạm để ứng dụng khác đọc được. Bản sao đó không được Orbit mã hóa bảo vệ khi còn nằm ngoài kho.';

  @override
  String recentShareConfirmBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Thao tác này giải mã một bản sao không mã hóa vào bộ nhớ tạm của Orbit, nơi ứng dụng khác có thể đọc. Bản sao vẫn nằm trên $_temp0 này.';
  }

  @override
  String get shareSelectFiles => 'Chọn tệp để chia sẻ.';

  @override
  String get shareUnavailable => 'Hiện không thể chia sẻ.';

  @override
  String get shareFilesFailed => 'Không thể chia sẻ các tệp đó.';

  @override
  String get openFileNoApp => 'Không có ứng dụng nào mở được tệp đó.';

  @override
  String get openFileFailed => 'Không thể mở tệp đó.';

  @override
  String get shareFileFailed => 'Không thể chia sẻ tệp đó.';

  @override
  String get compressProgressSingle => 'Đang nén…';

  @override
  String compressProgressMany(int count) {
    return 'Đang nén $count mục…';
  }

  @override
  String compressCreated(String name) {
    return 'Đã tạo $name.';
  }

  @override
  String get compressFailed => 'Không thể tạo tệp nén ZIP.';

  @override
  String libraryMovedToFolder(String name) {
    return 'Đã chuyển đến $name.';
  }

  @override
  String get libraryMoveFailed => 'Không thể di chuyển mục đó.';

  @override
  String get libraryFolderUnavailable => 'Thư mục đó không còn nữa.';

  @override
  String get pickerMoveToTitle => 'Di chuyển đến';

  @override
  String get pickerCopyToTitle => 'Sao chép đến';

  @override
  String get pickerMoveHere => 'Di chuyển đến đây';

  @override
  String get pickerCopyHere => 'Sao chép đến đây';

  @override
  String get pickerNoFolders => 'Không có thư mục nào ở đây';

  @override
  String get pickerLoadFailed => 'Không thể tải thư mục.';

  @override
  String pickerMovedOne(String destination) {
    return 'Đã chuyển 1 mục đến $destination.';
  }

  @override
  String pickerMovedMany(int count, String destination) {
    return 'Đã chuyển $count mục đến $destination.';
  }

  @override
  String pickerCopiedOne(String destination) {
    return 'Đã sao chép 1 mục đến $destination.';
  }

  @override
  String pickerCopiedMany(int count, String destination) {
    return 'Đã sao chép $count mục đến $destination.';
  }

  @override
  String get pickerMoveFailed => 'Không thể di chuyển các mục đó.';

  @override
  String get pickerCopyFailed => 'Không thể sao chép các mục đó.';

  @override
  String get archiveEmptyTitle => 'Tệp nén trống';

  @override
  String get archiveEmptyBody => 'Tệp ZIP này không có mục nào để giải nén.';

  @override
  String get archiveExtractionComplete => 'Đã giải nén xong';

  @override
  String archiveMoreErrors(int count) {
    return '+$count lỗi khác';
  }

  @override
  String get archiveOpenLibrary => 'Mở thư viện';

  @override
  String get archiveOpenFailedTitle => 'Không thể mở tệp nén';

  @override
  String get archiveReadFailed => 'Không thể đọc tệp nén này.';

  @override
  String archiveExtractingProgress(int done, int total) {
    return 'Đang giải nén $done/$total';
  }

  @override
  String get archiveExtracting => 'Đang giải nén…';

  @override
  String get archiveExtractAll => 'Giải nén tất cả';

  @override
  String archiveEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục',
    );
    return '$_temp0';
  }

  @override
  String archiveExtractedSummary(String files, String folders) {
    return 'Đã giải nén $files và $folders.';
  }

  @override
  String archiveSkippedSummary(String entries) {
    return 'Đã bỏ qua $entries.';
  }

  @override
  String archiveMoreErrorsInline(int count) {
    return ' (+$count lỗi khác)';
  }

  @override
  String get storageEmptyTitle => 'Chưa dùng dung lượng nào';

  @override
  String get storageEmptyBody => 'Các tệp bạn thêm sẽ hiện ở đây cùng kích thước, thư mục và bản trùng lặp.';

  @override
  String get storageLoadFailed => 'Không thể tải chi tiết dung lượng.';

  @override
  String get storageStoredInVault => 'Đã lưu trong kho của bạn';

  @override
  String get storageInTrash => 'Trong Thùng rác';

  @override
  String get storageInTrashSubtitle => 'Tệp đã xóa được giữ đến khi dọn sạch Thùng rác.';

  @override
  String get storageByCategory => 'Theo danh mục';

  @override
  String get storageByFolder => 'Theo thư mục';

  @override
  String get storageNoLiveFolders => 'Chưa có thư mục nào đang dùng.';

  @override
  String get storageVaultRoot => 'Thư mục gốc của kho';

  @override
  String get storageLargestFiles => 'Tệp lớn nhất';

  @override
  String get storageNoFiles => 'Chưa có tệp.';

  @override
  String get storageDuplicates => 'Bản trùng lặp';

  @override
  String get storageNoDuplicates => 'Không có tệp trùng lặp.';

  @override
  String storageCopiesEach(int count, String size) {
    return '$count bản · mỗi bản $size';
  }

  @override
  String storageReclaim(String size) {
    return 'Lấy lại $size';
  }

  @override
  String get tagsRenameTitle => 'Đổi tên thẻ';

  @override
  String get tagsTagNameLabel => 'Tên thẻ';

  @override
  String get tagsNameEmpty => 'Tên thẻ không được để trống.';

  @override
  String get tagsRenamed => 'Đã đổi tên thẻ.';

  @override
  String get tagsNothingToRename => 'Không có gì để đổi tên.';

  @override
  String get tagsRenameFailed => 'Không thể đổi tên thẻ đó.';

  @override
  String get tagsDeleteConfirmTitle => 'Xóa thẻ?';

  @override
  String tagsDeleteConfirmBody(String files) {
    return 'Gỡ thẻ này khỏi $files? Các tệp vẫn nằm trong kho của bạn.';
  }

  @override
  String get tagsDeleted => 'Đã xóa thẻ.';

  @override
  String get tagsDeleteFailed => 'Không thể xóa thẻ đó.';

  @override
  String tagsFilesSheetTitle(String tag) {
    return 'Tệp có thẻ \"$tag\"';
  }

  @override
  String get tagsFilesLoadFailed => 'Không thể tải tệp của thẻ này.';

  @override
  String get tagsFilesEmpty => 'Không tìm thấy tệp nào có thẻ này.';

  @override
  String get tagsSearchHint => 'Tìm thẻ';

  @override
  String get tagsLoadFailed => 'Không thể tải thẻ.';

  @override
  String get tagsEmptyTitle => 'Chưa có thẻ';

  @override
  String get tagsEmptyBody => 'Thẻ do OCR tạo hoặc được thêm vào tệp sẽ hiện ở đây.';

  @override
  String get tagsNoMatchesTitle => 'Không có thẻ phù hợp';

  @override
  String get tagsNoMatchesBody => 'Hãy thử từ khóa ngắn hơn.';

  @override
  String get tagsDeleteTooltip => 'Xóa thẻ';

  @override
  String get searchThisFolder => 'Thư mục này';

  @override
  String get searchDateAny => 'Mọi ngày';

  @override
  String get searchDateWeek => 'Tuần này';

  @override
  String get searchSizeAny => 'Mọi kích thước';

  @override
  String get searchSizeSmall => 'Nhỏ';

  @override
  String get searchSizeLarge => 'Lớn';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kết quả',
    );
    return '$_temp0';
  }

  @override
  String get searchFirstResultsHint => 'Đang hiện 200 kết quả đầu tiên';

  @override
  String get trashEmptyAction => 'Dọn sạch thùng rác';

  @override
  String get trashEmptyConfirmTitle => 'Dọn sạch thùng rác?';

  @override
  String trashEmptyConfirmBody(String items) {
    return 'Xóa vĩnh viễn $items? Không thể hoàn tác thao tác này.';
  }

  @override
  String trashPurgeSelectedBody(int count) {
    return 'Xóa vĩnh viễn $count mục? Không thể hoàn tác thao tác này.';
  }

  @override
  String get trashEmptied => 'Đã dọn sạch thùng rác.';

  @override
  String get trashEmptyFailed => 'Không thể dọn sạch Thùng rác.';

  @override
  String trashDeletedCount(int count) {
    return 'Đã xóa $count mục.';
  }

  @override
  String get viewerActionsSyncNote => 'Các thay đổi được đồng bộ với kho mã hóa của bạn.';

  @override
  String get viewerDetailsFormat => 'Định dạng';

  @override
  String get viewerDetailsUnavailable => 'Không có';

  @override
  String get viewerDetailsReading => 'Đang đọc…';

  @override
  String get viewerDetailsDimensions => 'Kích thước ảnh';

  @override
  String get viewerSettingsTitle => 'Cài đặt trình xem';

  @override
  String viewerThumbnailSemantics(int current, int total, String name) {
    return 'Hiện hình $current trên $total, $name';
  }

  @override
  String get viewerSettingsTooltip => 'Cài đặt trình xem';

  @override
  String get viewerFilmstripTitle => 'Dải hình thu nhỏ';

  @override
  String get viewerFilmstripBody => 'Hiện các hình thu nhỏ lân cận phía trên các thao tác.';

  @override
  String get viewerAutoplayTitle => 'Tự động phát video';

  @override
  String get viewerAutoplayBody => 'Phát video ngay khi mở.';

  @override
  String get viewerLoopTitle => 'Lặp lại video';

  @override
  String get viewerLoopBody => 'Phát lại video từ đầu khi kết thúc.';

  @override
  String get viewerSettingsSaveFailed => 'Không thể lưu cài đặt trình xem.';

  @override
  String get viewerFileStillSafeInVault => 'Tệp vẫn an toàn trong kho của bạn.';

  @override
  String get viewerNoMatches => 'Không có kết quả';

  @override
  String get findPreviousMatch => 'Kết quả trước';

  @override
  String get findNextMatch => 'Kết quả sau';

  @override
  String get viewerRotateTooltip => 'Xoay';

  @override
  String get viewerMoreTooltip => 'Thêm';

  @override
  String get viewerOpenAsPlaintextTitle => 'Mở ở dạng không mã hóa?';

  @override
  String get viewerShareAsPlaintextTitle => 'Chia sẻ ở dạng không mã hóa?';

  @override
  String viewerPlaintextDialogBody(String name) {
    return '\"$name\" sẽ được giải mã thành bản sao tạm không mã hóa trong orbit-tmp để ứng dụng khác dùng được.';
  }

  @override
  String get documentDecreaseTextSize => 'Giảm cỡ chữ';

  @override
  String get documentIncreaseTextSize => 'Tăng cỡ chữ';

  @override
  String get documentResetTextSize => 'Đặt lại cỡ chữ';

  @override
  String get documentFindInDocument => 'Tìm trong tài liệu';

  @override
  String get documentCloseFind => 'Đóng tìm kiếm';

  @override
  String get pdfOnlyWebEmailLinks => 'Chỉ có thể mở liên kết web và email.';

  @override
  String get pdfOpenExternalLinkTitle => 'Mở liên kết bên ngoài?';

  @override
  String get pdfOpenLinkFailed => 'Không thể mở liên kết.';

  @override
  String get pdfOutline => 'Mục lục';

  @override
  String get pdfCloseOutline => 'Đóng mục lục';

  @override
  String get pdfUntitled => 'Không có tiêu đề';

  @override
  String get pdfSearchPrompt => 'Nhập để tìm trong tài liệu này';

  @override
  String get pdfSearching => 'Đang tìm...';

  @override
  String pdfSearchingFound(int count) {
    return 'Đang tìm... đã thấy $count';
  }

  @override
  String get pdfOpening => 'Đang mở PDF';

  @override
  String get pdfOpenFailedTitle => 'Không thể mở PDF này.';

  @override
  String get pdfPasswordNeededBody => 'PDF này cần mật khẩu để mở. Tệp vẫn an toàn trong kho của bạn.';

  @override
  String get pdfSearchHint => 'Tìm trong tài liệu';

  @override
  String get pdfCloseSearch => 'Đóng tìm kiếm';

  @override
  String get pdfPreviousPage => 'Trang trước';

  @override
  String get pdfNextPage => 'Trang sau';

  @override
  String get pdfGoToPage => 'Đi đến trang';

  @override
  String pdfPageIndicator(int page, int pages) {
    return 'Trang $page / $pages';
  }

  @override
  String get pdfDayMode => 'Chế độ ban ngày';

  @override
  String get pdfNightMode => 'Chế độ ban đêm';

  @override
  String get pdfPasswordRequired => 'Cần mật khẩu';

  @override
  String get pdfPasswordWrong => 'Mật khẩu không đúng. Hãy thử lại.';

  @override
  String get pdfPasswordProtected => 'PDF này được bảo vệ bằng mật khẩu.';

  @override
  String get pdfShowPassword => 'Hiện mật khẩu';

  @override
  String get pdfHidePassword => 'Ẩn mật khẩu';

  @override
  String pdfPageRangeError(int count) {
    return 'Nhập số trang từ 1 đến $count.';
  }

  @override
  String get pdfPageNumberLabel => 'Số trang';

  @override
  String get mediaNoFurtherDetails => 'Không có thêm chi tiết.';

  @override
  String get mediaPlaybackFailed => 'Không thể phát.';

  @override
  String get mediaBackgroundStopped => 'Đã dừng phát trong nền';

  @override
  String get mediaPlayingInBackground => 'Đang phát trong nền';

  @override
  String get mediaBackgroundUnavailable => 'Không thể phát trong nền';

  @override
  String get mediaTracksTitle => 'Âm thanh và phụ đề';

  @override
  String get mediaSubtitles => 'Phụ đề';

  @override
  String get mediaTracksOff => 'Tắt';

  @override
  String get mediaNoEmbeddedTracks => 'Không có track nhúng.';

  @override
  String get mediaPlaybackDetails => 'Chi tiết phát';

  @override
  String get mediaOpening => 'Đang mở nội dung';

  @override
  String mediaCannotPlay(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Máy Mac',
        'pc': 'Máy tính',
        'other': 'Điện thoại',
      },
    );
    return '$_temp0 này không thể phát tệp này.';
  }

  @override
  String get mediaUnlockControls => 'Mở khóa điều khiển';

  @override
  String get mediaLockControls => 'Khóa điều khiển';

  @override
  String get mediaBack10Seconds => 'Lùi 10 giây';

  @override
  String get mediaForward10Seconds => 'Tiến 10 giây';

  @override
  String get mediaMute => 'Tắt tiếng';

  @override
  String get mediaUnmute => 'Bật tiếng';

  @override
  String get mediaPictureInPicture => 'Hình trong hình';

  @override
  String get mediaExitFullscreen => 'Thoát toàn màn hình';

  @override
  String get mediaFullscreen => 'Toàn màn hình';

  @override
  String get mediaReplay => 'Phát lại';

  @override
  String get mediaPlay => 'Phát';

  @override
  String get mediaStopBackground => 'Dừng phát trong nền';

  @override
  String get mediaPlayInBackground => 'Phát trong nền';

  @override
  String get mediaPlaybackSpeed => 'Tốc độ phát';

  @override
  String get mediaFitContain => 'Vừa khung';

  @override
  String get mediaFitCover => 'Phủ kín';

  @override
  String get mediaFitFill => 'Kéo giãn';

  @override
  String mediaFitHint(String fit) {
    return 'Khung hình: $fit';
  }

  @override
  String mediaVideoFitTooltip(String fit) {
    return 'Khung hình video: $fit';
  }

  @override
  String mediaVolumeHint(int percent) {
    return 'Âm lượng $percent%';
  }

  @override
  String mediaBrightnessHint(int percent) {
    return 'Độ sáng $percent%';
  }

  @override
  String get mediaOrientationTooltip => 'Hướng màn hình';

  @override
  String get mediaOrientationAuto => 'Tự động xoay';

  @override
  String get mediaOrientationPortrait => 'Dọc';

  @override
  String get mediaOrientationLandscape => 'Ngang';

  @override
  String mediaOrientationHint(String mode) {
    return 'Hướng: $mode';
  }

  @override
  String get lockUnlockTitle => 'Mở khóa Orbit';

  @override
  String get lockSubtitle => 'Orbit đang khóa';

  @override
  String get lockDescription => 'Xác minh khóa màn hình để mở kho của bạn.';

  @override
  String get lockScreenBody => 'Xác minh khóa màn hình để truy cập kho của bạn.';

  @override
  String get lockAuthCanceled => 'Đã hủy xác thực. Hãy thử lại.';

  @override
  String get settingsAppLockSaveFailed => 'Không thể lưu cài đặt khóa ứng dụng.';

  @override
  String settingsAppLockNoScreenLock(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Hãy đặt khóa màn hình trên $_temp0 trước.';
  }

  @override
  String get settingsAppLockEnableTitle => 'Bật khóa ứng dụng';

  @override
  String get settingsAppLockConfirmSubtitle => 'Xác nhận khóa màn hình';

  @override
  String get settingsAppLockConfirmDescription => 'Orbit sẽ yêu cầu khóa màn hình để mở.';

  @override
  String get settingsAppLockVerifyFailed => 'Không thể xác minh khóa màn hình.';

  @override
  String get settingsAppLockTitle => 'Khóa ứng dụng';

  @override
  String get settingsAppLockSubtitle => 'Yêu cầu khóa màn hình để mở Orbit';

  @override
  String get settingsBlockScreenshotsTitle => 'Chặn chụp màn hình';

  @override
  String get settingsBlockScreenshotsSubtitle => 'Ẩn Orbit trong ảnh chụp màn hình và ứng dụng gần đây';

  @override
  String get settingsLockAfter => 'Khóa sau';

  @override
  String get settingsLockImmediately => 'Ngay lập tức';

  @override
  String get settingsLockOneMinute => '1 phút';

  @override
  String get settingsLockFiveMinutes => '5 phút';

  @override
  String get settingsDataPrivacySection => 'Dữ liệu và quyền riêng tư';

  @override
  String get settingsColorSchemeLabel => 'Bảng màu';

  @override
  String get settingsAccentLabel => 'Màu nhấn';

  @override
  String get settingsAccentOrbitBlue => 'Xanh Orbit';

  @override
  String get settingsAccentDynamic => 'Động';

  @override
  String get settingsOpenSourceSection => 'Mã nguồn mở và pháp lý';

  @override
  String get settingsSecurityLockOn => 'Bật';

  @override
  String get settingsSecurityLockOff => 'Tắt';

  @override
  String get settingsBackupStatusConnected => 'Telegram';

  @override
  String get settingsBackupStatusWifi => 'Wi-Fi';

  @override
  String get settingsBackupStatusLocal => 'Cục bộ';

  @override
  String settingsOcrShortSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Nhận dạng văn bản trong ảnh và PDF trên $_temp0 này. Không có gì rời khỏi thiết bị.';
  }

  @override
  String settingsVersionLabel(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get librarySortTooltip => 'Sắp xếp';

  @override
  String get librarySortDate => 'Ngày';

  @override
  String get librarySortAscending => 'Tăng dần';

  @override
  String get librarySortDescending => 'Giảm dần';

  @override
  String get librarySortFoldersFirst => 'Thư mục trước';

  @override
  String get libraryFilterTooltip => 'Lọc theo loại';

  @override
  String get libraryDragToMoveHint => 'Kéo vào thư mục để di chuyển';

  @override
  String get shareFoldersUnsupported => 'Không thể chia sẻ thư mục.';

  @override
  String get shareLimitExceeded => 'Bạn có thể chia sẻ tối đa 50 tệp mỗi lần.';

  @override
  String get shareOrbitFilesTitle => 'Chia sẻ tệp Orbit';

  @override
  String get sharePrepareFailed => 'Không thể chuẩn bị tệp đó để chia sẻ.';

  @override
  String trashDeletedOn(String date) {
    return 'Đã xóa $date';
  }

  @override
  String get homeFoldersTitle => 'Thư mục';

  @override
  String get welcomeSlide2Title => 'Đám mây của bạn. Không qua trung gian.';

  @override
  String welcomeSlide2Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Tệp nằm trong kênh Telegram riêng tư của bạn và được mã hóa trước khi rời khỏi $_temp0.';
  }

  @override
  String get welcomeSlide3Title => 'Chỉ bạn giữ chìa khóa';

  @override
  String welcomeSlide3Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'thiết bị',
        'pc': 'thiết bị',
        'other': 'điện thoại',
      },
    );
    return 'Lưu 24 từ một lần để mở kho trên bất kỳ $_temp0 nào. Không ai khác có thể đặt lại chúng.';
  }

  @override
  String welcomeSlideIndicator(int current, int total) {
    return 'Trang $current trên $total';
  }

  @override
  String transfersSummaryLive(int active, int total) {
    return '$active/$total đang chạy';
  }

  @override
  String transfersSummaryQueued(int count) {
    return '$count đang đợi';
  }

  @override
  String transfersSummaryIssue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sự cố',
    );
    return '$_temp0';
  }

  @override
  String transfersSummaryDone(int count) {
    return '$count đã xong';
  }

  @override
  String transfersRateLimitCooldown(int seconds) {
    return 'Telegram yêu cầu Orbit tạm dừng · tiếp tục sau $seconds giây';
  }

  @override
  String get transfersRateLimitHardPaused => 'Đồng bộ Telegram đã tự động tạm dừng để bảo vệ tài khoản của bạn sau khi bị giới hạn tốc độ lâu hoặc nhiều lần. Hãy đợi vài phút rồi tiếp tục.';

  @override
  String get transfersRateLimitResume => 'Tiếp tục';

  @override
  String get telegramCredentialsGuidedSubtitle => 'Thiết lập một lần (~60 giây). Tạo khóa Telegram API miễn phí của riêng bạn để kho chỉ chạy dưới tài khoản của bạn.';

  @override
  String get telegramGuideStep1Title => 'Mở trang nhà phát triển của Telegram';

  @override
  String get telegramGuideStep1Body => 'Đăng nhập bằng số điện thoại rồi chạm API development tools.';

  @override
  String get telegramGuideStep2Title => 'Tạo khóa ứng dụng miễn phí';

  @override
  String get telegramGuideStep2Body => 'Nhập App title và Short name bất kỳ (như OrbitVault), chọn Android, để trống URL rồi chạm Create application.';

  @override
  String get telegramGuideStep3Title => 'Sao chép và quay lại Orbit';

  @override
  String get telegramGuideStep3Body => 'Sao chép App api_id và App api_hash (có thể chép cả hai dòng cùng lúc) rồi quay lại — Orbit sẽ tự động điền.';

  @override
  String get telegramPasteFromClipboard => 'Dán từ bảng nhớ tạm';

  @override
  String get telegramClipboardNothingFound => 'Không tìm thấy API ID hoặc API hash 32 ký tự trong bảng nhớ tạm. Hãy sao chép từ my.telegram.org rồi thử lại.';

  @override
  String get telegramApiHashInvalidLength => 'API hash phải gồm 32 chữ cái và chữ số.';

  @override
  String get telegramRiskNotice => 'Dùng khóa riêng giúp tài khoản của bạn tách biệt khỏi lưu lượng dùng chung. Telegram là nơi lưu trữ không chính thức, nên bạn nên dùng tài khoản phụ và giữ thêm một bản sao lưu khác.';

  @override
  String get settingsTelegramByoTitle => 'Dùng khóa Telegram API của riêng bạn';

  @override
  String get settingsTelegramByoBody => 'Khóa dùng chung gộp lưu lượng của mọi người dùng Orbit, làm tăng nguy cơ bị giới hạn tốc độ hoặc cấm và có thể làm ngừng đồng bộ nếu khóa bị hạn chế hoặc thu hồi. Khóa miễn phí của riêng bạn từ my.telegram.org giúp tách biệt tài khoản và để bạn kiểm soát việc đồng bộ. Các tệp và kênh Orbit Vault của bạn không bao giờ bị xóa — bạn chỉ cần xác nhận mã điện thoại một lần.';

  @override
  String get settingsTelegramByoAction => 'Chuyển sang khóa của tôi';

  @override
  String get settingsTelegramByoConfirmTitle => 'Chuyển sang khóa API của riêng bạn?';

  @override
  String get settingsTelegramByoConfirmBody => 'Khóa cá nhân an toàn hơn khóa dùng chung vì lưu lượng của bạn không bao giờ bị gộp với người dùng Orbit khác. Các tệp và kênh Orbit Vault của bạn được giữ nguyên vẹn — bạn chỉ cần xác nhận mã điện thoại một lần.';

  @override
  String get settingsTelegramByoConfirmAction => 'Tiếp tục';

  @override
  String get settingsTelegramPersonalKeyTitle => 'Khóa Telegram API cá nhân';

  @override
  String settingsTelegramPersonalKeySubtitle(String lastFour) {
    return 'Đang dùng khóa của bạn · API ID ···$lastFour';
  }

  @override
  String get settingsTelegramChangeKeyAction => 'Đổi khóa';

  @override
  String get settingsTelegramSwitchFailed => 'Không thể chuyển khóa Telegram API. Kho và các tệp hiện có của bạn không thay đổi. Hãy thử lại.';

  @override
  String get errorGeneric => 'Đã xảy ra lỗi. Hãy thử lại.';

  @override
  String get errorEnterName => 'Hãy nhập tên.';

  @override
  String get errorFolderInsideItself => 'Không thể đặt một thư mục vào chính nó.';

  @override
  String get errorChooseLiveFolder => 'Hãy chọn một thư mục đang dùng làm đích.';

  @override
  String get errorExportInsideApp => 'Hãy chọn thư mục xuất nằm ngoài dữ liệu ứng dụng Orbit.';

  @override
  String get errorOnlyTrashPurged => 'Chỉ có thể xóa hẳn các mục trong Thùng rác.';

  @override
  String get errorStagedFileMissing => 'Tệp đang chờ tải lên bị thiếu.';

  @override
  String get errorDestinationGone => 'Thư mục đích đó không còn tồn tại.';

  @override
  String get errorFileChanged => 'Tệp đó đã thay đổi trong khi đang được thêm.';

  @override
  String get errorFileGone => 'Tệp đó không còn tồn tại.';

  @override
  String get errorItemGone => 'Mục đó không còn tồn tại.';

  @override
  String get errorNoStoredContent => 'Tệp này không có nội dung đã lưu.';

  @override
  String get errorTypeNotPlayable => 'Không thể phát loại tệp này.';

  @override
  String errorFileOverLimit(String limit) {
    return 'Tệp đó vượt quá giới hạn $limit.';
  }

  @override
  String errorFilesOverLimit(String limit) {
    return 'Các tệp đó vượt quá giới hạn $limit.';
  }

  @override
  String errorTooManyParts(String limit) {
    return 'Tệp đó cần nhiều hơn $limit phần.';
  }

  @override
  String errorZipTooLarge(String limit) {
    return 'Tệp nén lớn hơn $limit.';
  }

  @override
  String errorZipExpandsTooLarge(String limit) {
    return 'Tệp nén sẽ lớn hơn $limit khi giải nén.';
  }

  @override
  String errorZipEntryTooLarge(String limit) {
    return 'Mục này lớn hơn $limit.';
  }

  @override
  String errorZipTooManyEntries(String limit) {
    return 'Tệp nén có nhiều hơn $limit mục.';
  }

  @override
  String get errorZipInvalid => 'Đây không phải là tệp ZIP hợp lệ.';

  @override
  String get errorZipEncrypted => 'Không hỗ trợ tệp ZIP được mã hóa.';

  @override
  String get errorZipSymlink => 'Không hỗ trợ liên kết tượng trưng.';

  @override
  String errorZipUnsafePath(String path) {
    return 'Đã bỏ qua đường dẫn không an toàn: $path';
  }

  @override
  String get errorCompressNothing => 'Hãy chọn ít nhất một mục để nén.';

  @override
  String get errorCompressItemGone => 'Một mục đã chọn không còn tồn tại.';

  @override
  String errorCompressTooLarge(String limit) {
    return 'Các tệp đã chọn lớn hơn $limit.';
  }

  @override
  String get bootstrapFailureVaultFolderReconnect => 'Không tìm thấy thư mục kho. Hãy kết nối lại hoặc khôi phục thư mục rồi thử lại.';

  @override
  String get updateErrorDownload => 'Không thể tải bản cập nhật.';

  @override
  String get updateErrorFileGone => 'Bản cập nhật đã tải không còn nữa.';

  @override
  String get updateErrorInstaller => 'Không thể khởi động trình cài đặt.';

  @override
  String get updateErrorVerify => 'Không thể xác minh bản cập nhật.';

  @override
  String get transferFailed => 'Truyền tải thất bại.';

  @override
  String transferFloodWait(int seconds) {
    return 'Telegram yêu cầu đợi $seconds giây.';
  }

  @override
  String get transferNotificationTitle => 'Orbit đang truyền tải';

  @override
  String transferNotificationProgress(int percent) {
    return 'Hoàn tất $percent%';
  }

  @override
  String get transferNotificationChannel => 'Hiện khi đang nhập tệp.';

  @override
  String durationSeconds(int seconds) {
    return '$seconds giây';
  }

  @override
  String durationMinutes(int minutes, int seconds) {
    return '$minutes phút $seconds giây';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String dateDayMonth(String weekday, int day, String month) {
    return '$weekday, $day $month';
  }

  @override
  String dateDayMonthYear(int day, String month, int year) {
    return '$day $month, $year';
  }

  @override
  String dateMonthYear(String month, int year) {
    return '$month, $year';
  }

  @override
  String mediaTrackNumber(int number) {
    return 'Track $number';
  }

  @override
  String get previewPasswordTitle => 'Tài liệu này được bảo vệ bằng mật khẩu';

  @override
  String get previewPasswordBody => 'Hãy gỡ mật khẩu để xem trước.';

  @override
  String previewDetected(String format) {
    return 'Đã nhận ra $format từ nội dung tệp.';
  }

  @override
  String get previewFileEmpty => 'Tệp này trống.';

  @override
  String get previewSvgSource => 'Đang hiện mã nguồn SVG.';

  @override
  String previewFirstOf(String shown, String total) {
    return 'Đang hiện $shown đầu tiên trong $total.';
  }

  @override
  String previewTruncated(int count) {
    return 'Bản xem trước bị cắt ở $count ký tự.';
  }

  @override
  String get previewUnavailable => 'Không thể xem trước định dạng này';

  @override
  String previewHexFirst(int count) {
    return 'Đang hiện $count byte đầu tiên ở dạng hex.';
  }

  @override
  String get previewHexHeader => 'Bản xem hex của phần đầu tệp.';

  @override
  String get previewFileTooLarge => 'Tệp này quá lớn để xem trước.';

  @override
  String get previewDocumentTooLarge => 'Tài liệu này quá lớn để xem trước.';

  @override
  String get previewTooManyParts => 'Tệp này có quá nhiều phần để xem trước.';

  @override
  String get previewDamaged => 'Không thể đọc tài liệu này. Có thể tệp đã bị hỏng.';

  @override
  String get previewReadDocumentFailed => 'Không thể đọc tài liệu này.';

  @override
  String get previewReadWordFailed => 'Không thể đọc tài liệu Word này.';

  @override
  String get previewReadSpreadsheetFailed => 'Không thể đọc bảng tính này.';

  @override
  String get previewReadPresentationFailed => 'Không thể đọc bản trình bày này.';

  @override
  String get previewReadBookFailed => 'Không thể đọc sách này.';

  @override
  String get previewNoText => 'Không tìm thấy văn bản đọc được.';

  @override
  String get previewNoTextLegacy => 'Không tìm thấy văn bản đọc được trong tệp định dạng cũ này.';

  @override
  String get previewNoTextPresentation => 'Không tìm thấy văn bản đọc được trong bản trình bày này.';

  @override
  String get previewLegacyPartial => 'Các định dạng cũ chỉ xem trước được một phần.';

  @override
  String get previewLegacyParsed => 'Định dạng cũ. Đang hiện văn bản trích xuất. Có thể thiếu định dạng và nội dung đa phương tiện.';

  @override
  String get previewLegacyRecovered => 'Định dạng cũ. Đang hiện văn bản khôi phục được. Có thể thiếu định dạng và một số nội dung.';

  @override
  String previewSlidesLimit(int count) {
    return 'Chỉ trích xuất $count trang chiếu đầu tiên.';
  }

  @override
  String previewSectionsLimit(int count) {
    return 'Chỉ trích xuất $count phần đầu tiên.';
  }

  @override
  String get previewCellsOmitted => 'Một số trang tính, hàng hoặc ô đã bị lược bỏ.';

  @override
  String get previewContentOmitted => 'Một số nội dung đã bị lược bỏ.';

  @override
  String get previewBinaryWorkbook => 'Văn bản trích xuất từ sổ tính nhị phân. Có thể thiếu một số nội dung.';

  @override
  String previewSheetName(int number) {
    return 'Trang tính $number';
  }

  @override
  String localVaultCreate(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Tạo kho trên $_temp0 này';
  }

  @override
  String get localVaultBody => 'Tệp của bạn được mã hóa và lưu trong thư mục bạn chọn.';

  @override
  String get syncTitle => 'Đồng bộ với Telegram';

  @override
  String syncSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Giữ một bản sao mã hóa của tệp và thư mục trong kênh Telegram riêng tư của bạn. Tệp vẫn nằm trên $_temp0 này.';
  }

  @override
  String syncOffNote(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Khi tắt đồng bộ, bản sao duy nhất nằm trên $_temp0 này. Bạn có thể bật sau trong Cài đặt.';
  }

  @override
  String get syncStatusOff => 'Tắt';

  @override
  String get syncStatusNotConnected => 'Chưa kết nối Telegram';

  @override
  String get syncStatusPaused => 'Đã tạm dừng';

  @override
  String get syncStatusSyncing => 'Đang đồng bộ';

  @override
  String get syncStatusWaiting => 'Đang chờ';

  @override
  String get syncStatusAttention => 'Cần chú ý';

  @override
  String get syncStatusUpToDate => 'Đã cập nhật';

  @override
  String syncLast(String when) {
    return 'Đồng bộ lần cuối: $when';
  }

  @override
  String syncFirstWarning(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Cho đến khi lần đồng bộ đầu tiên hoàn tất, mất $_temp0 này nghĩa là mất tệp. Chỉ cụm từ khôi phục thì không thể lấy lại chúng.';
  }

  @override
  String get syncWaitingBody => 'Orbit sẽ tự thử lại.';

  @override
  String get syncNotConnectedBody => 'Chưa có gì được tải lên cho đến khi bạn đăng nhập.';

  @override
  String get syncProblemConnection => 'Orbit không thể kết nối tới tài khoản Telegram của bạn. Hãy kiểm tra kết nối hoặc đăng nhập lại.';

  @override
  String syncProblemElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Kho này đã được thay đổi trên thiết bị khác. Đồng bộ đã dừng để không làm mất các thay đổi đó. Tệp trên $_temp0 này vẫn an toàn.';
  }

  @override
  String syncProblemUpload(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Tải lên liên tục thất bại. Tệp trên $_temp0 này vẫn an toàn và Orbit sẽ tiếp tục thử.';
  }

  @override
  String get syncConnect => 'Kết nối';

  @override
  String get syncPause => 'Tạm dừng';

  @override
  String get syncResume => 'Tiếp tục';

  @override
  String get syncOnConfirmTitle => 'Đồng bộ kho này với Telegram?';

  @override
  String get syncOffTitle => 'Tắt đồng bộ?';

  @override
  String syncOffBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Tệp vẫn nằm trên $_temp0 này. Bản sao trên Telegram cũng được giữ lại nhưng sẽ không còn được cập nhật.';
  }

  @override
  String get syncOffKeep => 'Giữ bản sao';

  @override
  String get syncOffDelete => 'Xóa bản sao';

  @override
  String get syncDeleteTitle => 'Xóa bản sao trên Telegram?';

  @override
  String syncDeleteBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Thao tác này xóa vĩnh viễn bản sao mã hóa khỏi Telegram. Bản sao duy nhất còn lại nằm trên $_temp0 này.';
  }

  @override
  String get syncDeleted => 'Đã xóa bản sao trên Telegram.';

  @override
  String get syncDeleteFailed => 'Đã tắt đồng bộ nhưng không thể xóa bản sao trên Telegram. Hãy kiểm tra kết nối rồi thử lại.';

  @override
  String get syncDeleteCopy => 'Xóa bản sao trên Telegram';

  @override
  String keepLocalTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Giữ tệp trên $_temp0 này';
  }

  @override
  String keepLocalSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Tải mọi thứ xuống để bản chính nằm trên $_temp0 này. Sau đó bạn có thể bật hoặc tắt đồng bộ.';
  }

  @override
  String keepLocalConfirmTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Giữ tệp trên $_temp0 này?';
  }

  @override
  String keepLocalConfirmBody(String device, String size) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Orbit sẽ tải $size tệp đã mã hóa về thư mục kho và kiểm tra chúng. Cụm từ khôi phục và bản sao trên Telegram vẫn được giữ, đồng bộ sẽ được bật sẵn.\n\nSau đó, chỉ thay đổi kho trên $_temp0 này. Thay đổi trên thiết bị khác sẽ không về đây và sẽ làm dừng đồng bộ.';
  }

  @override
  String get keepLocalAction => 'Tải xuống';

  @override
  String get keepLocalProgressTitle => 'Đang tải kho của bạn';

  @override
  String get keepLocalProgressBody => 'Hãy để Orbit mở. Nếu bạn dừng, kho vẫn giữ nguyên và bạn có thể tiếp tục sau. Orbit sẽ tải lại khi hoàn tất.';

  @override
  String get keepLocalPreparing => 'Đang kiểm tra kho của bạn...';

  @override
  String get keepLocalStop => 'Dừng';

  @override
  String get keepLocalStopped => 'Đã dừng tải xuống. Kho của bạn không thay đổi.';

  @override
  String get keepLocalUnfinished => 'Hãy hoàn tất hoặc hủy các lượt tải lên trong mục Truyền tải trước, rồi thử lại.';

  @override
  String keepLocalElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Danh sách tệp trên Telegram không khớp với $_temp0 này, có thể do thiết bị khác đã thay đổi kho. Không có gì bị thay đổi.';
  }

  @override
  String get keepLocalFailed => 'Không thể hoàn tất tải xuống. Kho của bạn không thay đổi. Hãy kiểm tra kết nối và dung lượng trống, rồi thử lại để tiếp tục.';

  @override
  String get macHome => 'Trang chủ';

  @override
  String get macForward => 'Tiến';

  @override
  String get macShowSidebar => 'Hiện thanh bên';

  @override
  String get macHideSidebar => 'Ẩn thanh bên';

  @override
  String get macAdd => 'Thêm';

  @override
  String get macMenuFile => 'Tệp';

  @override
  String get macMenuEdit => 'Sửa';

  @override
  String get macMenuView => 'Xem';

  @override
  String get macMenuGo => 'Đi';

  @override
  String get macMenuWindow => 'Cửa sổ';

  @override
  String get macMoveTo => 'Di chuyển đến…';

  @override
  String get macCopyTo => 'Sao chép đến…';

  @override
  String get macMoveToTrash => 'Chuyển vào Thùng rác';

  @override
  String get macDeselectAll => 'Bỏ chọn tất cả';

  @override
  String get macToggleSidebar => 'Hiện hoặc ẩn thanh bên';

  @override
  String get macEnclosingFolder => 'Thư mục chứa';

  @override
  String get macRedo => 'Làm lại';

  @override
  String get macCut => 'Cắt';

  @override
  String get macPaste => 'Dán';

  @override
  String get macMenuHelp => 'Trợ giúp';

  @override
  String get macShortcutsTitle => 'Phím tắt';

  @override
  String get macHelpSelecting => 'Chọn';

  @override
  String get macHelpFiles => 'Tệp và thư mục';

  @override
  String get macHelpWindow => 'Cửa sổ';

  @override
  String get macHelpSelectOne => 'Chọn một mục';

  @override
  String get macHelpSelectRange => 'Chọn một dải';

  @override
  String get macHelpSelectMore => 'Thêm hoặc bớt một mục';

  @override
  String get macHelpSelectBox => 'Chọn bằng khung';

  @override
  String get macHelpMoveSelection => 'Di chuyển vùng chọn';

  @override
  String get macHelpExtendSelection => 'Mở rộng vùng chọn';

  @override
  String get macHelpMoreActions => 'Thao tác khác';

  @override
  String get macHelpClick => 'Nhấp';

  @override
  String get macHelpDoubleClick => 'Nhấp đúp';

  @override
  String get macHelpShiftClick => 'Shift + nhấp';

  @override
  String get macHelpCommandClick => 'Command + nhấp';

  @override
  String get macHelpRightClick => 'Nhấp chuột phải';

  @override
  String get macHelpDrag => 'Kéo từ chỗ trống';

  @override
  String get macFilterFolders => 'Lọc thư mục';

  @override
  String macAddingFiles(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tệp',
    );
    return 'Đang thêm $_temp0 · $percent%';
  }

  @override
  String get detailsBackup => 'Sao lưu';

  @override
  String get backupOnTelegram => 'Trên Telegram';

  @override
  String get backupWaiting => 'Đang chờ tải lên';

  @override
  String backupLocalOnly(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'máy Mac',
        'pc': 'máy tính',
        'other': 'điện thoại',
      },
    );
    return 'Chỉ có trên $_temp0 này';
  }

  @override
  String get macCompressing => 'Đang nén…';

  @override
  String get macDeletingRemote => 'Đang xóa khỏi Telegram…';

  @override
  String get macDeleteWaiting => 'Đang chờ xóa khỏi Telegram';

  @override
  String get macDeleteKept => 'Các tệp đã xóa vẫn được giữ trên Telegram vì một thiết bị khác đã thay đổi kho này';

  @override
  String get trashDeleteRemoteNote => 'Bản sao mã hóa trên Telegram cũng bị xóa. Cụm từ khôi phục không thể lấy lại bản sao này.';

  @override
  String get macSyncOff => 'Đồng bộ đang tắt';

  @override
  String macSyncProgress(int done, int total) {
    return 'Đang đồng bộ $done/$total';
  }

  @override
  String macUndoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': 'Hoàn tác di chuyển',
        'copy': 'Hoàn tác sao chép',
        'rename': 'Hoàn tác đổi tên',
        'trash': 'Hoàn tác chuyển vào Thùng rác',
        'newFolder': 'Hoàn tác thư mục mới',
        'other': 'Hoàn tác',
      },
    );
    return '$_temp0';
  }

  @override
  String macRedoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': 'Làm lại di chuyển',
        'copy': 'Làm lại sao chép',
        'rename': 'Làm lại đổi tên',
        'trash': 'Làm lại chuyển vào Thùng rác',
        'newFolder': 'Làm lại thư mục mới',
        'other': 'Làm lại',
      },
    );
    return '$_temp0';
  }

  @override
  String get macUndone => 'Đã hoàn tác.';

  @override
  String get macRedone => 'Đã làm lại.';

  @override
  String get macUndoFailed => 'Không thực hiện được. Chưa có gì thay đổi.';

  @override
  String get macDuplicate => 'Nhân đôi';

  @override
  String macDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã nhân đôi $count mục.',
    );
    return '$_temp0';
  }

  @override
  String get macMoveHere => 'Di chuyển đến đây';

  @override
  String get macNothingToPaste => 'Hãy sao chép tệp trong Orbit hoặc Finder trước, rồi dán.';

  @override
  String get macHelpDragMove => 'Kéo vào thư mục';

  @override
  String get macHelpDragCopy => 'Option + kéo';

  @override
  String get errorPlacesChanged => 'Các mục này đã thay đổi kể từ đó, nên chưa có gì được thực hiện.';

  @override
  String get errorFolderNotEmpty => 'Thư mục này hiện đã có mục bên trong nên được giữ lại.';

  @override
  String clashTitle(String name) {
    return '“$name” đã tồn tại';
  }

  @override
  String clashBody(String folder) {
    return 'Đã có một mục trùng tên trong $folder.';
  }

  @override
  String get clashReplaceNote => 'Thay thế sẽ chuyển mục hiện có vào Thùng rác.';

  @override
  String get clashMergeNote => 'Gộp sẽ đưa mọi thứ vào một thư mục. Các tệp trùng tên đều được giữ lại.';

  @override
  String get clashKeepBoth => 'Giữ cả hai';

  @override
  String get clashReplace => 'Thay thế';

  @override
  String get clashMerge => 'Gộp';

  @override
  String get clashSkip => 'Bỏ qua';

  @override
  String clashApplyAll(int count) {
    return 'Áp dụng cho tất cả (còn $count)';
  }

  @override
  String get errorNameTaken => 'Tên đó đã được dùng trong thư mục này.';

  @override
  String get renameExtensionTitle => 'Đổi phần mở rộng?';

  @override
  String renameExtensionBody(String name) {
    return 'Tệp sẽ có tên “$name”. Tệp có thể không mở được nữa.';
  }

  @override
  String get renameExtensionKeep => 'Giữ phần mở rộng';

  @override
  String get renameExtensionChange => 'Đổi';

  @override
  String macRenameTitle(int count) {
    return 'Đổi tên $count mục';
  }

  @override
  String get macRenameReplaceMode => 'Thay văn bản';

  @override
  String get macRenameAddMode => 'Thêm văn bản';

  @override
  String get macRenameNumberMode => 'Đánh số';

  @override
  String get macRenameFind => 'Tìm';

  @override
  String get macRenameWith => 'Thay bằng';

  @override
  String get macRenameBefore => 'Trước tên';

  @override
  String get macRenameAfter => 'Sau tên';

  @override
  String get macRenameBase => 'Tên';

  @override
  String get macRenameProblem => 'Một số tên bị trống hoặc đã được dùng.';

  @override
  String get trashSearchHint => 'Tìm trong Thùng rác';

  @override
  String get trashFolderEmpty => 'Thư mục này trống.';

  @override
  String trashTotalSize(String size) {
    return 'Tổng dung lượng: $size.';
  }

  @override
  String get trashRestoreAskTitle => 'Khôi phục vào đâu?';

  @override
  String get trashRestoreInTrash => 'Thư mục gốc cũng đang ở trong Thùng rác.';

  @override
  String get trashRestoreGone => 'Thư mục gốc không còn tồn tại.';

  @override
  String get trashRestoreFolderToo => 'Khôi phục cả thư mục';

  @override
  String get trashRestoreChoose => 'Chọn thư mục…';

  @override
  String get trashRestoreTo => 'Khôi phục vào';

  @override
  String get trashDateDeleted => 'Ngày xóa';

  @override
  String get macImportPreparing => 'Đang chuẩn bị nhập…';

  @override
  String macImportProgress(int done, int total) {
    return 'Đang nhập $done/$total';
  }

  @override
  String macImportPaused(int done, int total) {
    return 'Đã tạm dừng nhập · $done/$total';
  }

  @override
  String get macImportCancel => 'Hủy nhập';

  @override
  String get macImportTitle => 'Nhập các tệp này?';

  @override
  String macImportTooLarge(int count) {
    return 'Vượt giới hạn 4 GB nên bị bỏ qua: $count';
  }

  @override
  String macImportDuplicates(int count) {
    return 'Bỏ qua tệp đã có trong kho ($count)';
  }

  @override
  String macImportNoSpace(String needed, String free) {
    return 'Không đủ dung lượng trống. Cần $needed, còn trống $free.';
  }

  @override
  String get macImportNothing => 'Không có gì để nhập ở đây.';

  @override
  String macImportDone(int count) {
    return 'Số tệp đã thêm: $count';
  }

  @override
  String macImportStopped(int count) {
    return 'Đã dừng nhập. Số tệp đã thêm: $count';
  }

  @override
  String get macImportFailedTitle => 'Một số tệp chưa được nhập';

  @override
  String get macImportLink => 'Liên kết không được nhập.';

  @override
  String get macImportChoose => 'Chọn tệp hoặc thư mục để nhập. Bản gốc vẫn ở nguyên chỗ.';

  @override
  String get errorDiskFull => 'Không đủ dung lượng trống.';

  @override
  String get macExport => 'Xuất';

  @override
  String get macExportMessage => 'Chọn nơi lưu. Tệp đã xuất không được mã hóa.';

  @override
  String macExporting(int done, int total) {
    return 'Đang xuất $done/$total';
  }

  @override
  String macExportDone(int count) {
    return 'Số tệp đã xuất: $count';
  }

  @override
  String macExportStopped(int count) {
    return 'Đã dừng xuất. Số tệp đã xuất: $count';
  }

  @override
  String get macExportFailedTitle => 'Một số tệp chưa được xuất';

  @override
  String get clashOverwriteNote => 'Thay thế sẽ ghi đè tệp hiện có. Không thể hoàn tác.';

  @override
  String get transfersClearCompleted => 'Xóa các lượt truyền đã hoàn tất';

  @override
  String get transfersClearFailed => 'Không thể xóa danh sách.';
}
