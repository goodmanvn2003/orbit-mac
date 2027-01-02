import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionRestore => 'Restaurar';

  @override
  String get actionView => 'Ver';

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionCreate => 'Crear';

  @override
  String get actionRename => 'Cambiar nombre';

  @override
  String get actionDetails => 'Detalles';

  @override
  String get actionUpdate => 'Actualizar';

  @override
  String get actionTryAgain => 'Inténtalo de nuevo';

  @override
  String get actionOk => 'OK';

  @override
  String get actionStartOver => 'Empezar de nuevo';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get commonFolder => 'Carpeta';

  @override
  String get commonFile => 'Archivo';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String foldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '1 carpeta',
    );
    return '$_temp0';
  }

  @override
  String get bootstrapOpeningSemantics => 'Abriendo tu bóveda';

  @override
  String get bootstrapUnlocking => 'Desbloqueando tu bóveda';

  @override
  String get storageOpenFailureTitle => 'Orbit no pudo abrir el almacenamiento de la app';

  @override
  String get storageOpenFailureBody => 'Libera un poco de espacio o reinicia la aplicación y vuelve a intentarlo.';

  @override
  String get shareAddFailed => 'No se pudo añadir ese archivo.';

  @override
  String get addedToTransfers => 'Añadido a Transferencias';

  @override
  String get bootstrapFailureTitle => 'Orbit no pudo abrir tu bóveda';

  @override
  String get bootstrapRetrySemantics => 'Reintentar abrir la bóveda';

  @override
  String get bootstrapStartOverSemantics => 'Empezar de nuevo y quitar el acceso local';

  @override
  String get bootstrapStartOverRemoveSemantics => 'Quitar el acceso local y empezar de nuevo';

  @override
  String get startOverTitle => '¿Empezar de nuevo?';

  @override
  String get startOverDetailNoSession => 'Esto elimina la clave guardada y los datos de la sesión de Telegram en este dispositivo. Los archivos de la bóveda permanecen hasta que restaures una frase o borres el almacenamiento de la app.';

  @override
  String get startOverDetailWithSession => 'Esto borra los datos locales de esta bóveda, la clave guardada y los datos de la sesión de Telegram en este dispositivo. Puedes restaurarla más tarde con tu frase de recuperación.';

  @override
  String get bootstrapFailureKeyRead => 'No se pudo leer la clave guardada de la bóveda.';

  @override
  String get bootstrapFailureVaultRead => 'No se pudieron leer los archivos de la bóveda. Inténtalo de nuevo.';

  @override
  String get bootstrapFailureTelegramNotReady => 'Telegram no está listo. Inténtalo de nuevo.';

  @override
  String get bootstrapFailureGeneric => 'Algo salió mal al abrir la bóveda.';

  @override
  String get bootstrapFailureVaultFolderMissing => 'No se encontró la carpeta local de la bóveda.';

  @override
  String get bootstrapFailureResetFailed => 'No se pudo restablecer la bóveda local.';

  @override
  String get bootstrapFailureVaultNotFoundTelegram => 'No se encontró ninguna copia de seguridad para esta frase en tus canales de Telegram. Revisa la frase y la cuenta de Telegram y toca Reintentar. Empezar de nuevo crea una bóveda nueva.';

  @override
  String get bootstrapFailureVaultNotFoundLocal => 'No se encontraron datos de bóveda en este dispositivo para esta frase. Si esta bóveda tenía copia en Telegram, elige Empezar de nuevo, conecta Telegram primero y luego restaura.';

  @override
  String get tabLibrary => 'Biblioteca';

  @override
  String get tabRecent => 'Recientes';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String updateBannerTitle(String version) {
    return 'Orbit $version ya está disponible';
  }

  @override
  String get updateBannerDismissTooltip => 'Descartar actualización';

  @override
  String get transfersPillHint => 'Abre Transferencias';

  @override
  String transfersPillLabel(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Subiendo $_temp0 · $percent%';
  }

  @override
  String get settingsAppearanceSection => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String themeFollowingPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Sigue a este $_temp0. Elige Claro u Oscuro para cambiarlo.';
  }

  @override
  String get themeDarkOn => 'Los colores oscuros están activados en Orbit.';

  @override
  String get themeLightOn => 'Los colores claros están activados en Orbit.';

  @override
  String get themeSaveFailed => 'No se pudo guardar la apariencia.';

  @override
  String get settingsDynamicColorTitle => 'Color dinámico';

  @override
  String get settingsDynamicColorSubtitle => 'Adapta los colores al fondo de pantalla en Android 12 o superior.';

  @override
  String get settingsDynamicColorSemantics => 'Color dinámico del fondo de pantalla';

  @override
  String get settingsLanguageSection => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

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
  String get languageSaveFailed => 'No se pudo guardar el idioma.';

  @override
  String get settingsSecuritySection => 'Seguridad';

  @override
  String get recoveryPhraseTitle => 'Frase de recuperación';

  @override
  String get settingsRecoveryPhraseSubtitle => 'Muestra o copia las 24 palabras que restauran esta bóveda.';

  @override
  String get settingsLocalIndexTitle => 'Índice local';

  @override
  String settingsLocalIndexSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Los nombres, tamaños y carpetas están en una base de datos SQLCipher cifrada en este $_temp0. El contenido de los archivos permanece sellado.';
  }

  @override
  String get settingsBackupSection => 'Copia de seguridad';

  @override
  String get settingsBackupWifiTitle => 'Solo Wi-Fi';

  @override
  String get settingsBackupWifiSubtitle => 'Subir solo con conexión Wi-Fi.';

  @override
  String get settingsBackupWifiSemantics => 'Subidas solo por Wi-Fi';

  @override
  String get settingsBackupChargingTitle => 'Solo cargando';

  @override
  String get settingsBackupChargingSubtitle => 'Subir solo mientras se carga.';

  @override
  String get settingsBackupChargingSemantics => 'Subidas solo al cargar';

  @override
  String get settingsBackupCameraTitle => 'Carpeta de cámara';

  @override
  String get settingsBackupCameraNotSet => 'No configurada';

  @override
  String get settingsBackupCameraRemove => 'Quitar';

  @override
  String get settingsTelegramBackupTitle => 'Copia de seguridad en Telegram';

  @override
  String get settingsTelegramBackupSubtitle => 'Guarda archivos cifrados en tu propio canal privado. La misma frase de recuperación.';

  @override
  String get settingsTelegramConnectedTitle => 'Copia en Telegram conectada';

  @override
  String get settingsTelegramConnectedSubtitle => 'Los archivos cifrados se guardan en tu propio canal privado de Telegram.';

  @override
  String get settingsTelegramConfirmTitle => '¿Copia de seguridad en Telegram?';

  @override
  String get settingsTelegramConfirmBody => 'Iniciarás sesión con tu número de teléfono. Orbit creará un canal privado, subirá tus archivos cifrados y mantendrá la misma frase de recuperación.';

  @override
  String get settingsTelegramConfirmAction => 'Continuar';

  @override
  String get settingsTelegramProgressTitle => 'Creando copia en Telegram';

  @override
  String get settingsTelegramProgressBody => 'Mantén la app abierta mientras se suben los archivos cifrados.';

  @override
  String get settingsTelegramProgressPreparing => 'Preparando tu copia...';

  @override
  String settingsTelegramProgressCount(int done, int total) {
    return '$done de $total partes cifradas';
  }

  @override
  String settingsTelegramMigrateFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'No se pudo crear la copia en Telegram. Tu bóveda sigue siendo local en este $_temp0. Comprueba tu conexión e inténtalo de nuevo.';
  }

  @override
  String get settingsDataSection => 'Datos';

  @override
  String get settingsTrashTitle => 'Papelera';

  @override
  String get settingsTrashSubtitle => 'Restaura elementos o elimínalos de forma permanente.';

  @override
  String get transfersTitle => 'Transferencias';

  @override
  String get settingsTransfersSubtitle => 'Consulta las subidas, pausa o cancélalas y revisa los archivos completados.';

  @override
  String get settingsExportTitle => 'Exportar descifrado';

  @override
  String get settingsExportSubtitleProgress => 'Escribiendo archivos en la carpeta que elegiste...';

  @override
  String get settingsExportSubtitle => 'Escribe cada archivo como texto sin cifrar en una carpeta que elijas.';

  @override
  String get settingsVaultSection => 'Bóveda';

  @override
  String get settingsHealthTitle => 'Salud';

  @override
  String get settingsHealthSubtitle => 'Verifica que las partes almacenadas aún se descifren.';

  @override
  String get settingsAboutSection => 'Acerca de';

  @override
  String get settingsUpdatesTitle => 'Actualizaciones de la app';

  @override
  String get settingsWhereFilesTitle => 'Dónde viven los archivos';

  @override
  String settingsWhereFilesSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Las bóvedas locales se quedan en este $_temp0. Conecta Telegram al configurar o en Ajustes para guardar archivos cifrados en tu propio canal.';
  }

  @override
  String get settingsDesignGalleryTitle => 'Galería de diseño';

  @override
  String get settingsDesignGallerySubtitle => 'Color, tipografía, botones, chips, tarjetas y estados.';

  @override
  String get settingsSourceCodeTitle => 'Código fuente';

  @override
  String get settingsMitTitle => 'Licencia MIT';

  @override
  String get settingsMitSubtitle => 'Orbit se publica bajo la licencia MIT. El texto completo está en el repositorio de código fuente.';

  @override
  String get settingsTelegramApiTitle => 'API de Telegram';

  @override
  String get settingsTelegramApiSubtitle => 'El inicio de sesión con Telegram usa la API de Telegram. Orbit no está afiliado a Telegram ni cuenta con su respaldo.';

  @override
  String get settingsSourceCopied => 'Enlace del código fuente copiado.';

  @override
  String get folderPickerFailed => 'No se pudo abrir el selector de carpetas.';

  @override
  String exportFailedCount(int exported, String path) {
    return 'Se exportaron $exported archivos a $path.';
  }

  @override
  String exportFailedPartial(int exported, int failed) {
    return 'Se exportaron $exported archivos. No se pudieron escribir $failed.';
  }

  @override
  String get exportVaultFailed => 'No se pudo exportar la bóveda.';

  @override
  String get cameraFolderSaveFailed => 'No se pudo guardar la carpeta de cámara.';

  @override
  String get updateStatusCheck => 'Buscar actualizaciones';

  @override
  String get updateStatusChecking => 'Comprobando...';

  @override
  String get updateStatusUpToDate => 'Tienes la última versión';

  @override
  String get updateStatusAvailableGeneric => 'Actualización disponible';

  @override
  String updateStatusAvailableVersion(String version) {
    return 'Actualización a $version disponible';
  }

  @override
  String get updateStatusDownloading => 'Descargando actualización...';

  @override
  String get updateStatusDownloaded => 'Actualización descargada';

  @override
  String get updateStatusAwaitingPermission => 'Permite instalar apps para continuar';

  @override
  String get updateStatusInstalling => 'Abriendo el instalador...';

  @override
  String get updateStatusError => 'No se pudieron buscar actualizaciones. Toca para reintentar.';

  @override
  String get updateSheetTitle => 'Actualizar Orbit';

  @override
  String get updateWhatsNew => 'Novedades';

  @override
  String get updateHighlightsFallback => 'Correcciones de errores y mejoras de rendimiento.';

  @override
  String updateVersionOnly(String version) {
    return 'Versión $version';
  }

  @override
  String updateVersionFrom(String current, String version) {
    return 'Versión $current → $version';
  }

  @override
  String get updateChecking => 'Buscando actualizaciones...';

  @override
  String get updateUpToDate => 'Tienes la última versión.';

  @override
  String get updateCheckFailed => 'No se pudieron buscar actualizaciones.';

  @override
  String get updateCheckPrompt => 'Busca la última versión de Orbit.';

  @override
  String get updateReadyToInstall => 'La actualización está lista para instalarse.';

  @override
  String get updateInstall => 'Instalar';

  @override
  String get updatePermissionMessage => 'Permite que Orbit instale apps en la siguiente pantalla y luego vuelve aquí. La instalación continúa automáticamente.';

  @override
  String get updatePermissionSettings => 'Abrir ajustes de permisos';

  @override
  String get updateInstalling => 'Abriendo el instalador del sistema...';

  @override
  String get updateErrorFallback => 'No se pudo actualizar Orbit.';

  @override
  String updateDownloading(String received) {
    return 'Descargando... $received';
  }

  @override
  String updateDownloadProgress(int percent, String received, String total) {
    return '$percent% · $received de $total';
  }

  @override
  String get recoveryNoKey => 'No hay ninguna clave de bóveda guardada en este dispositivo.';

  @override
  String get recoveryReadFailed => 'No se pudo leer la clave de la bóveda. Inténtalo de nuevo.';

  @override
  String get recoveryReading => 'Leyendo...';

  @override
  String get recoveryConfirmReason => 'mostrar tu frase de recuperación';

  @override
  String get recoveryNotConfirmed => 'Orbit no pudo confirmar que eres tú, así que la frase sigue oculta.';

  @override
  String get recoveryShowButton => 'Mostrar frase de recuperación';

  @override
  String recoveryNeedWords(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'dispositivo',
        'pc': 'dispositivo',
        'other': 'teléfono',
      },
    );
    return 'Necesitas estas palabras para abrir la bóveda en otro $_temp0. Orbit no puede restablecerlas por ti.';
  }

  @override
  String get recoveryCopied => 'Frase de recuperación copiada';

  @override
  String get recoveryCopy => 'Copiar frase de recuperación';

  @override
  String get recoveryHide => 'Ocultar frase de recuperación';

  @override
  String get recoveryWarning => 'Cualquiera que tenga estas 24 palabras puede leer tu bóveda. Mantenlas en privado y nunca las compartas.';

  @override
  String get onboardingCreateFailed => 'No se pudo crear la bóveda. Inténtalo de nuevo.';

  @override
  String get vaultLocationMessage => 'Elige dónde guarda Orbit los archivos cifrados de tu bóveda.';

  @override
  String get vaultLocationChoose => 'Usar esta carpeta';

  @override
  String get onboardingPhraseReadFailed => 'No se pudo leer esa frase. Inténtalo de nuevo.';

  @override
  String get onboardingSaveKeyFailed => 'No se pudo guardar la clave de la bóveda. Inténtalo de nuevo.';

  @override
  String get restoreErrorWrongWordCount => 'Una frase de recuperación tiene 24 palabras. Comprueba la cantidad e inténtalo de nuevo.';

  @override
  String get restoreErrorUnknownWord => 'Una de esas palabras no está en la lista de palabras de recuperación.';

  @override
  String get restoreErrorBadChecksum => 'Esas palabras no forman una frase de recuperación válida.';

  @override
  String get welcomeTagline => 'Guarda tus archivos de forma privada en tu propia cuenta de Telegram. Todo sigue cifrado.';

  @override
  String get welcomeNoAccount => 'Sin cuenta de Orbit. Sin servidor de Orbit.';

  @override
  String get welcomeCreateVault => 'Crear bóveda';

  @override
  String get welcomeCreatingVault => 'Creando bóveda...';

  @override
  String get welcomeRestoreVault => 'Restaurar bóveda';

  @override
  String get welcomeTelegramSignIn => 'Iniciar sesión con Telegram';

  @override
  String get restoreBackTooltip => 'Volver a la bienvenida';

  @override
  String get restoreTitle => 'Restaurar una bóveda';

  @override
  String get restoreSubtitle => 'Introduce la frase de recuperación de 24 palabras que guardaste al crear esta bóveda.';

  @override
  String get restorePhraseHelper => '24 palabras separadas por espacios.';

  @override
  String get restoringVault => 'Restaurando bóveda...';

  @override
  String get restoreTelegramConnectedDetail => 'Cuenta de Telegram conectada. Restaura para abrir tu bóveda.';

  @override
  String get restoreTelegramConnectDetail => '¿Guardado en un canal de Telegram? Conecta primero la misma cuenta y luego introduce tu frase.';

  @override
  String get restoreTelegramConnected => 'Telegram conectado';

  @override
  String get restoreTelegramConnect => 'Conectar cuenta de Telegram';

  @override
  String get telegramConfirmTitle => 'Ya estás conectado';

  @override
  String get telegramCreateVault => 'Crear bóveda nueva';

  @override
  String get telegramCreatingVault => 'Creando bóveda...';

  @override
  String get telegramCreateVaultHelper => 'Empezar de cero.';

  @override
  String get telegramRestoreExisting => 'Restaurar bóveda existente';

  @override
  String get telegramRestoreExistingHelper => 'Usa tu frase de recuperación de 24 palabras.';

  @override
  String get telegramFilledFromClipboard => 'Rellenado desde el portapapeles.';

  @override
  String get telegramBrowserFailed => 'No se pudo abrir un navegador. Visita my.telegram.org/apps';

  @override
  String get telegramCouldNotContinue => 'No se pudo conectar con Telegram. Inténtalo de nuevo.';

  @override
  String get telegramEnterApiId => 'Introduce un ID de API válido.';

  @override
  String get telegramEnterApiHash => 'Introduce tu hash de API.';

  @override
  String get telegramMissingCredentials => 'No se pudo iniciar el inicio de sesión. Inténtalo de nuevo.';

  @override
  String get telegramSaveCredentialsFailed => 'No se pudo guardar tu inicio de sesión de Telegram. Inténtalo de nuevo.';

  @override
  String get telegramEnterPhone => 'Introduce tu número de teléfono.';

  @override
  String get telegramEnterCode => 'Introduce el código que envió Telegram.';

  @override
  String get telegramCodeResent => 'Código enviado de nuevo. Revisa Telegram.';

  @override
  String get telegramEnterPassword => 'Introduce tu contraseña.';

  @override
  String get telegramOtherDeviceTitle => 'Iniciar sesión de otra manera';

  @override
  String get telegramOtherDeviceMessage => 'El inicio de sesión por QR aún no es compatible. Vuelve e inicia sesión con un código por teléfono.';

  @override
  String get telegramRegistrationTitle => 'Se necesita registro';

  @override
  String get telegramRegistrationMessage => 'Telegram te pidió registrar este número. Esta versión no puede completar el registro. Vuelve e intenta con otro número.';

  @override
  String get telegramFinishingSignIn => 'Finalizando el inicio de sesión...';

  @override
  String get telegramSignInEndedTitle => 'El inicio de sesión con Telegram terminó';

  @override
  String get telegramSignInEndedMessage => 'Este intento de inicio de sesión terminó. Vuelve e inténtalo de nuevo.';

  @override
  String get telegramConnecting => 'Conectando con Telegram...';

  @override
  String get telegramCredentialsSubtitle => 'Introduce los datos de tu propia app de Telegram para continuar.';

  @override
  String get telegramLegalDisclosure => 'Orbit no está afiliado a Telegram.';

  @override
  String get telegramOpenApiPage => 'Abrir my.telegram.org';

  @override
  String get telegramApiSteps => '1. Inicia sesión en el navegador.\n2. Abre Herramientas de desarrollo de API y crea una app.\n3. Copia el ID de API y luego el hash de API. Orbit rellena las casillas cuando regreses.';

  @override
  String get telegramApiIdLabel => 'ID de API';

  @override
  String get telegramApiHashLabel => 'Hash de API';

  @override
  String get telegramApiFreeNote => 'Consíguelos gratis en my.telegram.org para tu propia app';

  @override
  String get telegramContinue => 'Continuar';

  @override
  String get telegramPhoneTitle => 'Introduce tu número de teléfono';

  @override
  String get telegramPhoneSubtitle => 'Telegram envía un código a este número.';

  @override
  String get telegramPhoneLabel => 'Número de teléfono';

  @override
  String get telegramCountryCode => 'Código del país';

  @override
  String get telegramCountrySearch => 'Buscar país o código';

  @override
  String get telegramSendCode => 'Enviar código';

  @override
  String get telegramCodeTitle => 'Introduce el código';

  @override
  String get telegramCodeSubtitle => 'Escribe el código que te envió Telegram.';

  @override
  String get telegramCodeLabel => 'Código';

  @override
  String get telegramResendCode => 'Reenviar código';

  @override
  String get telegramVerifyCode => 'Verificar código';

  @override
  String get telegramPasswordTitle => 'Introduce tu contraseña';

  @override
  String get telegramPasswordSubtitle => 'Tu cuenta tiene una contraseña de dos pasos.';

  @override
  String telegramPasswordHint(String hint) {
    return 'Pista: $hint';
  }

  @override
  String get telegramPasswordLabel => 'Contraseña';

  @override
  String get telegramSignInButton => 'Iniciar sesión';

  @override
  String get telegramConnectingButton => 'Conectando...';

  @override
  String get libraryImportTooltip => 'Importar archivo';

  @override
  String get libraryImport => 'Importar';

  @override
  String get libraryLoadMoreFailed => 'No se pudo cargar más. Toca para reintentar.';

  @override
  String get libraryOptionsTooltip => 'Opciones de la biblioteca';

  @override
  String get libraryNewFolder => 'Nueva carpeta';

  @override
  String get libraryRewindThisFolder => 'Rebobinar esta carpeta';

  @override
  String get librarySearchTooltip => 'Buscar';

  @override
  String get librarySearchPlaceholder => 'Buscar archivos';

  @override
  String libraryEncryptedOnPhone(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Cifrado en este $_temp0';
  }

  @override
  String libraryEncryptedSemantics(String device, String files, String folders) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Cifrado en este $_temp0, $files, $folders. Abre Salud.';
  }

  @override
  String libraryCategorySemantics(String label, String count, String page) {
    return '$label, $count. Abre la página $page.';
  }

  @override
  String get homeCategoriesTitle => 'Categorías';

  @override
  String get homeViewAll => 'Ver todo';

  @override
  String get homeCategoryApps => 'Aplicaciones';

  @override
  String get homeCollectionsTitle => 'Colecciones';

  @override
  String get homeSafeFolder => 'Carpeta segura';

  @override
  String get homeSafeFolderSoon => 'La carpeta segura llegará pronto';

  @override
  String get libraryShowListTooltip => 'Mostrar lista';

  @override
  String get libraryShowGridTooltip => 'Mostrar cuadrícula';

  @override
  String get libraryVaultOpenFailed => 'No se pudo abrir la bóveda guardada.';

  @override
  String get libraryLoadFailed => 'No se pudo cargar la biblioteca.';

  @override
  String get libraryEmptyTitle => 'Aquí aún no hay nada';

  @override
  String libraryEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Toca Importar para añadir archivos. Se cifran en este $_temp0 antes de guardarse, así que tu carpeta sigue siendo privada en este dispositivo.';
  }

  @override
  String libraryMoreActionsTooltip(String name) {
    return 'Más acciones para $name';
  }

  @override
  String get librarySaveCopy => 'Guardar una copia';

  @override
  String get libraryRenameNameLabel => 'Nombre';

  @override
  String get libraryRenamed => 'Se cambió el nombre.';

  @override
  String get libraryRenameFailed => 'No se pudo cambiar el nombre de ese elemento.';

  @override
  String get librarySaveCopyDialogTitle => 'Guardar una copia en';

  @override
  String librarySaved(String name) {
    return 'Se guardó $name.';
  }

  @override
  String get librarySaveFailed => 'No se pudo guardar ese archivo.';

  @override
  String get libraryFilePickerFailed => 'No se pudo abrir el selector de archivos.';

  @override
  String get libraryCouldNotReadFile => 'No se pudo leer ese archivo.';

  @override
  String libraryAddedFiles(int added) {
    return 'Se añadieron $added archivos a Transferencias';
  }

  @override
  String libraryAddedSomeFiles(int added, int total) {
    return 'Se añadieron $added de $total archivos a Transferencias';
  }

  @override
  String get libraryFolderNameLabel => 'Nombre de la carpeta';

  @override
  String get libraryFolderCreated => 'Carpeta creada.';

  @override
  String get libraryFolderCreateFailed => 'No se pudo crear la carpeta.';

  @override
  String get movedToTrash => 'Se movió a la Papelera.';

  @override
  String get libraryDeleteFailed => 'No se pudo eliminar ese elemento.';

  @override
  String libraryRestored(String name) {
    return 'Se restauró $name.';
  }

  @override
  String get libraryRestoreFailed => 'No se pudo restaurar ese elemento.';

  @override
  String get detailsType => 'Tipo';

  @override
  String get detailsSize => 'Tamaño';

  @override
  String get detailsLocation => 'Ubicación';

  @override
  String get detailsModified => 'Modificado';

  @override
  String get detailsStored => 'Guardado';

  @override
  String get detailsEncryptedBeforeStorage => 'Cifrado antes de guardarse';

  @override
  String detailsFileType(String type) {
    return 'Archivo $type';
  }

  @override
  String get categoryLoadFailedTitle => 'No se pudieron cargar los archivos';

  @override
  String categoryLoadFailedBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'No se pudo leer la biblioteca en este $_temp0. Inténtalo de nuevo.';
  }

  @override
  String get categoryBackToLibrary => 'Volver a la biblioteca';

  @override
  String get categoryEmptyBody => 'Los archivos de esta categoría aparecen aquí, del más reciente al más antiguo, en todas tus carpetas.';

  @override
  String get categoryEmptyImages => 'Aún no hay imágenes';

  @override
  String get categoryEmptyVideos => 'Aún no hay videos';

  @override
  String get categoryEmptyAudio => 'Aún no hay audio';

  @override
  String get categoryEmptyDocuments => 'Aún no hay documentos';

  @override
  String get categoryEmptyOther => 'Aún no hay otros archivos';

  @override
  String get categoryEmptyAll => 'Aún no hay archivos';

  @override
  String get categoryToday => 'Hoy';

  @override
  String get categoryYesterday => 'Ayer';

  @override
  String get recentEarlier => 'Antes';

  @override
  String daysAgo(int days) {
    return 'Hace $days días';
  }

  @override
  String get monthJan => 'ene';

  @override
  String get monthFeb => 'feb';

  @override
  String get monthMar => 'mar';

  @override
  String get monthApr => 'abr';

  @override
  String get monthMay => 'may';

  @override
  String get monthJun => 'jun';

  @override
  String get monthJul => 'jul';

  @override
  String get monthAug => 'ago';

  @override
  String get monthSep => 'sep';

  @override
  String get monthOct => 'oct';

  @override
  String get monthNov => 'nov';

  @override
  String get monthDec => 'dic';

  @override
  String get weekdayMonShort => 'lun';

  @override
  String get weekdayTueShort => 'mar';

  @override
  String get weekdayWedShort => 'mié';

  @override
  String get weekdayThuShort => 'jue';

  @override
  String get weekdayFriShort => 'vie';

  @override
  String get weekdaySatShort => 'sáb';

  @override
  String get weekdaySunShort => 'dom';

  @override
  String get recentLoadFailed => 'No se pudieron cargar los archivos recientes.';

  @override
  String get recentEmptyTitle => 'No hay archivos recientes';

  @override
  String get recentEmptyBody => 'Cada archivo que importas aparece aquí, del más reciente al más antiguo, en todas tus carpetas.';

  @override
  String get recentBrowseLibrary => 'Explorar biblioteca';

  @override
  String get searchHint => 'Buscar nombres';

  @override
  String get searchClearTooltip => 'Borrar búsqueda';

  @override
  String get searchEmptyTitle => 'Busca en tu bóveda';

  @override
  String searchEmptyBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Escribe un nombre para buscar. La búsqueda se queda en este $_temp0.';
  }

  @override
  String get searchRecent => 'Búsquedas recientes';

  @override
  String get searchSuggestionsTitle => 'Quizás estés buscando';

  @override
  String get searchFiltersTitle => 'Filtros';

  @override
  String get searchByNameOnly => 'Buscar solo por nombre';

  @override
  String get utilitiesTitle => 'Utilidades';

  @override
  String get searchFailedTitle => 'No se pudo buscar.';

  @override
  String get searchFailedBody => 'Inténtalo de nuevo en un momento.';

  @override
  String get searchNoMatchesTitle => 'Sin coincidencias.';

  @override
  String get searchNoMatchesBody => 'Prueba con un prefijo más corto u otro nombre.';

  @override
  String get trashLoadFailed => 'No se pudo cargar la Papelera.';

  @override
  String get trashEmptyTitle => 'La papelera está vacía.';

  @override
  String get trashEmptyBody => 'Los archivos eliminados esperan aquí hasta que los restaures o los elimines de forma permanente.';

  @override
  String get trashPurge => 'Eliminar permanentemente';

  @override
  String get trashDeleteConfirmTitle => '¿Eliminar de forma permanente?';

  @override
  String get deleteConfirmTitle => '¿Mover a la papelera?';

  @override
  String get deleteConfirmAction => 'Mover a la papelera';

  @override
  String deleteConfirmSingleBody(String name) {
    return '$name se moverá a la papelera. Puedes restaurarlo más tarde.';
  }

  @override
  String deleteConfirmManyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos se moverán a la papelera. Puedes restaurarlos más tarde.',
      one: '1 elemento se moverá a la papelera. Puedes restaurarlo más tarde.',
    );
    return '$_temp0';
  }

  @override
  String get exportConfirmTitle => '¿Exportar archivos descifrados?';

  @override
  String get exportConfirmBody => 'Cada archivo se escribirá como texto plano en la carpeta que elijas. Esa copia descifrada queda fuera de la bóveda hasta que la borres.';

  @override
  String get exportConfirmAction => 'Elegir carpeta';

  @override
  String get cameraFolderRemoveConfirmTitle => '¿Quitar carpeta de cámara?';

  @override
  String cameraFolderRemoveConfirmBody(String path) {
    return '$path dejará de importarse automáticamente.';
  }

  @override
  String get cancelUploadConfirmTitle => '¿Cancelar subida?';

  @override
  String cancelUploadConfirmBody(String name) {
    return '$name dejará de subirse y los datos de transferencia sin terminar se descartarán.';
  }

  @override
  String trashDeleteConfirmBody(String name) {
    return 'Se eliminará $name y todo lo que contiene. Esta acción no se puede deshacer.';
  }

  @override
  String trashDeleted(String name) {
    return 'Se eliminó $name.';
  }

  @override
  String get trashPurgeFailed => 'No se pudo eliminar permanentemente ese elemento.';

  @override
  String get rewindTitle => 'Rebobinar';

  @override
  String get rewindLoadFailed => 'No se pudo cargar el historial.';

  @override
  String get rewindEmptyTitle => 'Aún no hay historial.';

  @override
  String get rewindEmptyBody => 'Los cambios de esta carpeta aparecerán aquí cuando los hagas.';

  @override
  String get rewindNothingAtTime => 'No había nada en esta carpeta en este momento.';

  @override
  String get rewindRestoreName => 'Restaurar nombre';

  @override
  String get rewindDeleted => 'Eliminado';

  @override
  String rewindRenamedTo(String name) {
    return 'Se cambió el nombre a $name.';
  }

  @override
  String get rewindRenameFailed => 'No se pudo cambiar el nombre de ese elemento.';

  @override
  String get healthRepairNone => 'No se pudo reparar ninguna parte. Es posible que falte la paridad o que esté dañada.';

  @override
  String get healthRepairedOne => 'Se reparó 1 parte con la paridad.';

  @override
  String healthRepairedMany(int count) {
    return 'Se repararon $count partes con la paridad.';
  }

  @override
  String get healthRepairFailed => 'No se pudo completar la reparación. Inténtalo de nuevo.';

  @override
  String get healthUnknownFile => 'Archivo desconocido';

  @override
  String get healthScanningButton => 'Analizando...';

  @override
  String get healthScanAgain => 'Analizar de nuevo';

  @override
  String get healthPartsChecked => 'Partes comprobadas';

  @override
  String get healthMissing => 'Faltantes';

  @override
  String get healthUnreadable => 'Ilegibles';

  @override
  String get healthMissingStatus => 'Faltante';

  @override
  String get healthUnreadableStatus => 'Ilegible';

  @override
  String get healthIssuesSection => 'Problemas';

  @override
  String get healthParityInfo => 'Orbit guarda paridad para archivos de varias partes. Reparar reconstruye una parte faltante con las partes que quedan y la paridad. Si falta la paridad o faltan demasiadas partes, Orbit lo indica y no cambia nada.';

  @override
  String get healthRepairing => 'Reparando...';

  @override
  String get healthRepairButton => 'Reparar partes faltantes';

  @override
  String get healthStatusFailed => 'No se pudo completar el análisis. Inténtalo de nuevo.';

  @override
  String get healthStatusChecking => 'Comprobando las partes guardadas...';

  @override
  String get healthStatusNotChecked => 'Aún no comprobado.';

  @override
  String get healthStatusNothingToCheck => 'Aún no hay nada que comprobar.';

  @override
  String get healthStatusAllIntact => 'Todas las partes comprobadas están intactas.';

  @override
  String get healthStatusOneNeedsAttention => '1 parte necesita atención.';

  @override
  String healthStatusManyNeedAttention(int count) {
    return '$count partes necesitan atención.';
  }

  @override
  String get healthLastCheckedReading => 'Leyendo solo el texto cifrado local.';

  @override
  String get healthLastCheckedImportThenScan => 'Importa un archivo y luego analiza de nuevo.';

  @override
  String healthLastChecked(String time) {
    return 'Última comprobación: $time';
  }

  @override
  String get healthRingSemanticsNoParts => 'Salud de la bóveda, ninguna parte comprobada';

  @override
  String healthRingSemanticsPercent(int percent) {
    return 'Salud de la bóveda, $percent por ciento verificado';
  }

  @override
  String get healthVerified => 'verificado';

  @override
  String healthPartStatus(int number, String status) {
    return 'Parte $number · $status';
  }

  @override
  String healthPartStatusWithDetail(int number, String status, String detail) {
    return 'Parte $number · $status · $detail';
  }

  @override
  String get viewerOpenFailed => 'No se pudo abrir este archivo.';

  @override
  String get viewerOpeningFile => 'Abriendo archivo';

  @override
  String get viewerShowImageFailed => 'No se pudo mostrar esta imagen.';

  @override
  String get viewerReadFileFailed => 'No se pudo leer este archivo.';

  @override
  String get viewerBinaryTooBigTitle => 'Este archivo es demasiado grande para previsualizarlo';

  @override
  String viewerBinaryTooBigBody(String size) {
    return 'Es un archivo binario ($size), así que no hay nada legible que mostrar. Guarda una copia para abrirlo en otra aplicación.';
  }

  @override
  String get viewerReadingDocument => 'Leyendo documento';

  @override
  String get viewerPreviousImage => 'Imagen anterior';

  @override
  String get viewerNextImage => 'Imagen siguiente';

  @override
  String get viewerDoubleTapZoom => 'Toca dos veces para ampliar';

  @override
  String get viewerResetZoom => 'Restablecer zoom';

  @override
  String viewerPageIndicator(int current, int total) {
    return '$current de $total';
  }

  @override
  String viewerPageSemantics(int current, int total, String name) {
    return 'Imagen $current de $total, $name';
  }

  @override
  String get viewerDeleteFailed => 'No se pudo eliminar ese archivo.';

  @override
  String get viewerRestoreFailed => 'No se pudo restaurar ese archivo.';

  @override
  String transfersActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activas',
      one: '1 activa',
    );
    return '$_temp0';
  }

  @override
  String get transfersLoadFailed => 'No se pudieron cargar las transferencias.';

  @override
  String get transfersEmptyTitle => 'No hay nada en tránsito';

  @override
  String get transfersEmptyBody => 'Los archivos que importas aparecen aquí. Las subidas se ejecutan mientras Orbit está abierto y conservan su lugar si sales de esta pantalla.';

  @override
  String get transfersBrowseLibrary => 'Explorar biblioteca';

  @override
  String get transfersActionUnavailable => 'Esa acción no está disponible en este momento.';

  @override
  String get transfersCompletedSection => 'Completadas';

  @override
  String get transfersPreparing => 'Preparando';

  @override
  String get transfersStateUploading => 'Subiendo';

  @override
  String get transfersStateWaiting => 'En espera';

  @override
  String get transfersStatePaused => 'En pausa';

  @override
  String get transfersStateFailed => 'Falló';

  @override
  String get transfersStateComplete => 'Completado';

  @override
  String get transfersStateCancelled => 'Cancelado';

  @override
  String get transfersEstimating => 'Calculando';

  @override
  String transfersSpeedLeft(String speed, String eta) {
    return '$speed · faltan $eta';
  }

  @override
  String transfersPartsProgress(int done, int total) {
    return '$done de $total partes';
  }

  @override
  String transfersBytesProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get transfersPausing => 'Pausando…';

  @override
  String get transfersResuming => 'Reanudando…';

  @override
  String get transfersCancelling => 'Cancelando…';

  @override
  String get transfersRetrying => 'Reintentando…';

  @override
  String get transfersPrioritizing => 'Priorizando…';

  @override
  String get transferPause => 'Pausar';

  @override
  String get transferResume => 'Reanudar';

  @override
  String get transferPrioritize => 'Priorizar';

  @override
  String transferCancelSemantics(String name) {
    return 'Cancelar subida de $name';
  }

  @override
  String transferPauseSemantics(String name) {
    return 'Pausar subida de $name';
  }

  @override
  String transferPrioritizeSemantics(String name) {
    return 'Priorizar subida de $name';
  }

  @override
  String transferResumeSemantics(String name) {
    return 'Reanudar subida de $name';
  }

  @override
  String transferRetrySemantics(String name) {
    return 'Reintentar subida de $name';
  }

  @override
  String get filterAll => 'Todo';

  @override
  String get filterImages => 'Imágenes';

  @override
  String get filterVideos => 'Videos';

  @override
  String get filterAudio => 'Audio';

  @override
  String get filterDocuments => 'Documentos';

  @override
  String get filterOther => 'Otros';

  @override
  String get settingsOcrTitle => 'OCR en el dispositivo';

  @override
  String settingsOcrSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Reconoce texto en fotos y PDF en este $_temp0. El texto y las etiquetas se guardan en tu base de datos cifrada y nada se envía a un servidor.';
  }

  @override
  String get settingsOcrSemantics => 'OCR en el dispositivo';

  @override
  String get settingsOcrSaveFailed => 'No se pudo guardar el ajuste de OCR.';

  @override
  String get settingsResilienceSection => 'Resistencia';

  @override
  String get settingsResilientTitle => 'Modo resistente';

  @override
  String get settingsResilientSubtitle => 'Guarda fragmentos de paridad cifrados en un segundo canal privado de Telegram para poder reconstruir partes faltantes. Disponible para bóvedas en Telegram. Vuelve a abrir la bóveda para aplicarlo.';

  @override
  String get settingsResilientSemantics => 'Modo resistente';

  @override
  String get settingsResilientSaveFailed => 'No se pudo guardar el ajuste del modo resistente.';

  @override
  String get viewerOcrTooltip => 'Reconocer texto';

  @override
  String get ocrSheetTitle => 'OCR en el dispositivo';

  @override
  String ocrNotice(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Funciona en este $_temp0. El texto y las etiquetas reconocidos permanecen en tu base de datos cifrada de la bóveda.';
  }

  @override
  String get ocrScanning => 'Leyendo texto en este dispositivo...';

  @override
  String get ocrUnavailable => 'El OCR en el dispositivo no está disponible en este dispositivo.';

  @override
  String get ocrFailed => 'No se pudo leer texto de este archivo.';

  @override
  String get ocrEmpty => 'No se encontró texto en este archivo.';

  @override
  String get ocrBusy => 'El OCR ya está en marcha.';

  @override
  String get ocrRecognizedText => 'Texto reconocido';

  @override
  String get ocrTagsLabel => 'Etiquetas';

  @override
  String get ocrTagFieldHint => 'Añadir una etiqueta';

  @override
  String get ocrTagAddTooltip => 'Añadir etiqueta';

  @override
  String ocrRemoveTagSemantics(String tag) {
    return 'Quitar la etiqueta $tag';
  }

  @override
  String get ocrScanAgain => 'Escanear de nuevo';

  @override
  String ocrSaveFailed(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'No se pudieron guardar las etiquetas en este $_temp0.';
  }

  @override
  String get ocrSave => 'Guardar';

  @override
  String ocrSaved(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Guardado en este $_temp0.';
  }

  @override
  String get actionMove => 'Mover';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get actionShare => 'Compartir';

  @override
  String get actionOpen => 'Abrir';

  @override
  String get actionOpenWith => 'Abrir con';

  @override
  String get actionHistory => 'Historial';

  @override
  String get actionFavorite => 'Favorito';

  @override
  String get actionHide => 'Archivar';

  @override
  String get actionCompress => 'Comprimir';

  @override
  String get actionSelectAll => 'Seleccionar todo';

  @override
  String get actionClearAll => 'Quitar selección';

  @override
  String get actionCloseSelection => 'Cerrar selección';

  @override
  String get actionUnlock => 'Desbloquear';

  @override
  String get actionGo => 'Ir';

  @override
  String get actionDone => 'Listo';

  @override
  String get actionClear => 'Limpiar';

  @override
  String selectionCount(int count) {
    return '$count seleccionados';
  }

  @override
  String commonVaultPath(String path) {
    return 'Bóveda / $path';
  }

  @override
  String libraryLocationPath(String path) {
    return 'Biblioteca / $path';
  }

  @override
  String get detailsCreated => 'Creado';

  @override
  String get sidebarQuickAccess => 'ACCESO RÁPIDO';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get sidebarCategories => 'Categorías';

  @override
  String get hiddenItemsTitle => 'Archivados';

  @override
  String get storageTitle => 'Almacenamiento';

  @override
  String get sidebarRecentFolders => 'Carpetas recientes';

  @override
  String hiddenItemShown(String name) {
    return '$name vuelve a estar en la biblioteca.';
  }

  @override
  String get hiddenUnhideFailed => 'No se pudo sacar ese elemento del archivo.';

  @override
  String get hiddenEmptyTitle => 'El archivo está vacío';

  @override
  String get hiddenEmptyBody => 'Los elementos que mueves al archivo desde la biblioteca aparecen aquí.';

  @override
  String get favoritesEmptyTitle => 'No hay favoritos aún';

  @override
  String get favoritesEmptyBody => 'Marca archivos y carpetas para encontrarlos aquí.';

  @override
  String get hiddenUnhideButton => 'Desarchivar';

  @override
  String get hiddenItemSubtitle => 'Archivado';

  @override
  String get libraryHideFromLibrary => 'Mover al archivo';

  @override
  String get historyOpFolderCreated => 'Carpeta creada';

  @override
  String get historyOpVersionAdded => 'Versión añadida';

  @override
  String get historyOpFileAdded => 'Archivo añadido';

  @override
  String historyOpAdded(String name) {
    return 'Se añadió $name';
  }

  @override
  String get historyOpRenamed => 'Se cambió el nombre';

  @override
  String historyOpRenamedTo(String name) {
    return 'Se cambió el nombre a $name';
  }

  @override
  String get historyOpMoved => 'Movido';

  @override
  String get historyOpMovedToTrashLower => 'Movido a la papelera';

  @override
  String get historyOpMovedToTrash => 'Movido a la Papelera';

  @override
  String get historyOpRestored => 'Restaurado';

  @override
  String get historyOpRestoredFromTrash => 'Restaurado desde la Papelera';

  @override
  String get historyOpPermanentlyDeleted => 'Eliminado permanentemente';

  @override
  String get historyOpDeletedPermanently => 'Eliminado permanentemente';

  @override
  String get historyOpCreatedFolder => 'Carpeta creada';

  @override
  String get historyOpImportedFile => 'Archivo importado';

  @override
  String get historyLoadFailedTitle => 'No se pudo cargar el historial';

  @override
  String get historyEmptyTitle => 'Aún no hay historial';

  @override
  String get historyEmptyBody => 'Los cambios de este elemento aparecerán aquí.';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String get favoriteAdd => 'Añadir a favoritos';

  @override
  String get favoriteRemoveShort => 'Quitar de favoritos';

  @override
  String get libraryBrowseArchive => 'Explorar archivo';

  @override
  String get batchRenameTitle => 'Renombrar en lote';

  @override
  String batchSelected(int count) {
    return '$count elementos seleccionados';
  }

  @override
  String get batchPrefixLabel => 'Prefijo';

  @override
  String get batchSuffixLabel => 'Sufijo';

  @override
  String get batchAddNumbering => 'Añadir numeración';

  @override
  String get batchStartAtLabel => 'Empezar en';

  @override
  String batchRenamedMany(int count) {
    return 'Se cambió el nombre a $count elementos.';
  }

  @override
  String get batchRenameFailed => 'No se pudo cambiar el nombre de esos elementos.';

  @override
  String movedCountToTrash(int count) {
    return 'Se movieron $count elementos a la Papelera.';
  }

  @override
  String restoredCountItems(int count) {
    return 'Se restauraron $count elementos.';
  }

  @override
  String get hiddenFromLibrary => 'Movido al archivo.';

  @override
  String hiddenCountItems(int count) {
    return '$count elementos movidos al archivo.';
  }

  @override
  String get libraryHideFailed => 'No se pudo mover ese elemento al archivo.';

  @override
  String get favoriteAdded => 'Añadido a favoritos.';

  @override
  String get favoriteRemoved => 'Quitado de favoritos.';

  @override
  String get favoriteUpdateFailed => 'No se pudieron actualizar los favoritos.';

  @override
  String get shareOutsideTitle => '¿Compartir fuera de Orbit?';

  @override
  String shareCountTitle(int count) {
    return '¿Compartir $count archivos?';
  }

  @override
  String shareCountOutsideTitle(int count) {
    return '¿Compartir $count archivos fuera de Orbit?';
  }

  @override
  String get openOutsideTitle => '¿Abrir fuera de Orbit?';

  @override
  String get outboundConfirmBody => 'Orbit descifrará una copia en texto plano en una carpeta temporal para que otra app pueda leerla. Ese texto plano sale del cifrado de Orbit mientras exista fuera de la bóveda.';

  @override
  String recentShareConfirmBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Esto descifra una copia en texto plano en el almacenamiento temporal de Orbit, donde otras apps pueden leerla. La copia permanece en este $_temp0.';
  }

  @override
  String get shareSelectFiles => 'Selecciona archivos para compartir.';

  @override
  String get shareUnavailable => 'Compartir no está disponible en este momento.';

  @override
  String get shareFilesFailed => 'No se pudieron compartir esos archivos.';

  @override
  String get openFileNoApp => 'Ninguna app puede abrir ese archivo.';

  @override
  String get openFileFailed => 'No se pudo abrir ese archivo.';

  @override
  String get shareFileFailed => 'No se pudo compartir ese archivo.';

  @override
  String get compressProgressSingle => 'Comprimiendo…';

  @override
  String compressProgressMany(int count) {
    return 'Comprimiendo $count elementos…';
  }

  @override
  String compressCreated(String name) {
    return 'Se creó $name.';
  }

  @override
  String get compressFailed => 'No se pudo crear el archivo ZIP.';

  @override
  String libraryMovedToFolder(String name) {
    return 'Movido a $name.';
  }

  @override
  String get libraryMoveFailed => 'No se pudo mover ese elemento.';

  @override
  String get libraryFolderUnavailable => 'Esa carpeta ya no está disponible.';

  @override
  String get pickerMoveToTitle => 'Mover a';

  @override
  String get pickerCopyToTitle => 'Copiar a';

  @override
  String get pickerMoveHere => 'Mover aquí';

  @override
  String get pickerCopyHere => 'Copiar aquí';

  @override
  String get pickerNoFolders => 'No hay carpetas aquí';

  @override
  String get pickerLoadFailed => 'No se pudieron cargar las carpetas.';

  @override
  String pickerMovedOne(String destination) {
    return 'Se movió 1 elemento a $destination.';
  }

  @override
  String pickerMovedMany(int count, String destination) {
    return 'Se movieron $count elementos a $destination.';
  }

  @override
  String pickerCopiedOne(String destination) {
    return 'Se copió 1 elemento a $destination.';
  }

  @override
  String pickerCopiedMany(int count, String destination) {
    return 'Se copiaron $count elementos a $destination.';
  }

  @override
  String get pickerMoveFailed => 'No se pudieron mover esos elementos.';

  @override
  String get pickerCopyFailed => 'No se pudieron copiar esos elementos.';

  @override
  String get archiveEmptyTitle => 'Archivo vacío';

  @override
  String get archiveEmptyBody => 'Este archivo ZIP no tiene entradas para extraer.';

  @override
  String get archiveExtractionComplete => 'Extracción completada';

  @override
  String archiveMoreErrors(int count) {
    return '+$count más';
  }

  @override
  String get archiveOpenLibrary => 'Abrir biblioteca';

  @override
  String get archiveOpenFailedTitle => 'No se pudo abrir el archivo';

  @override
  String get archiveReadFailed => 'No se pudo leer este archivo.';

  @override
  String archiveExtractingProgress(int done, int total) {
    return 'Extrayendo $done/$total';
  }

  @override
  String get archiveExtracting => 'Extrayendo…';

  @override
  String get archiveExtractAll => 'Extraer todo';

  @override
  String archiveEntriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
    );
    return '$_temp0';
  }

  @override
  String archiveExtractedSummary(String files, String folders) {
    return 'Se extrajeron $files y $folders.';
  }

  @override
  String archiveSkippedSummary(String entries) {
    return 'Se omitieron $entries.';
  }

  @override
  String archiveMoreErrorsInline(int count) {
    return ' (+$count más)';
  }

  @override
  String get storageEmptyTitle => 'Aún no se usa almacenamiento';

  @override
  String get storageEmptyBody => 'Los archivos que añadas aparecerán aquí con tamaños, carpetas y duplicados.';

  @override
  String get storageLoadFailed => 'No se pudieron cargar los detalles de almacenamiento.';

  @override
  String get storageStoredInVault => 'Guardado en tu bóveda';

  @override
  String get storageInTrash => 'En la Papelera';

  @override
  String get storageInTrashSubtitle => 'Archivos eliminados retenidos hasta que se vacíe la Papelera.';

  @override
  String get storageByCategory => 'Por categoría';

  @override
  String get storageByFolder => 'Por carpeta';

  @override
  String get storageNoLiveFolders => 'Aún no hay carpetas activas.';

  @override
  String get storageVaultRoot => 'Raíz de la bóveda';

  @override
  String get storageLargestFiles => 'Archivos más grandes';

  @override
  String get storageNoFiles => 'Aún no hay archivos.';

  @override
  String get storageDuplicates => 'Duplicados';

  @override
  String get storageNoDuplicates => 'No hay archivos duplicados.';

  @override
  String storageCopiesEach(int count, String size) {
    return '$count copias · $size cada una';
  }

  @override
  String storageReclaim(String size) {
    return 'Recuperar $size';
  }

  @override
  String get tagsRenameTitle => 'Cambiar nombre de etiqueta';

  @override
  String get tagsTagNameLabel => 'Nombre de etiqueta';

  @override
  String get tagsNameEmpty => 'El nombre de la etiqueta no puede estar vacío.';

  @override
  String get tagsRenamed => 'Etiqueta renombrada.';

  @override
  String get tagsNothingToRename => 'Nada que renombrar.';

  @override
  String get tagsRenameFailed => 'No se pudo cambiar el nombre de esa etiqueta.';

  @override
  String get tagsDeleteConfirmTitle => '¿Eliminar etiqueta?';

  @override
  String tagsDeleteConfirmBody(String files) {
    return '¿Quitar esta etiqueta de $files? Los archivos permanecen en tu bóveda.';
  }

  @override
  String get tagsDeleted => 'Etiqueta eliminada.';

  @override
  String get tagsDeleteFailed => 'No se pudo eliminar esa etiqueta.';

  @override
  String tagsFilesSheetTitle(String tag) {
    return 'Archivos con la etiqueta \"$tag\"';
  }

  @override
  String get tagsFilesLoadFailed => 'No se pudieron cargar los archivos de esta etiqueta.';

  @override
  String get tagsFilesEmpty => 'No se encontraron archivos para esta etiqueta.';

  @override
  String get tagsSearchHint => 'Buscar etiquetas';

  @override
  String get tagsLoadFailed => 'No se pudieron cargar las etiquetas.';

  @override
  String get tagsEmptyTitle => 'Aún no hay etiquetas';

  @override
  String get tagsEmptyBody => 'Las etiquetas creadas por OCR o añadidas a archivos aparecen aquí.';

  @override
  String get tagsNoMatchesTitle => 'No hay etiquetas coincidentes';

  @override
  String get tagsNoMatchesBody => 'Prueba una búsqueda más corta.';

  @override
  String get tagsDeleteTooltip => 'Eliminar etiqueta';

  @override
  String get searchThisFolder => 'Esta carpeta';

  @override
  String get searchDateAny => 'Cualquier fecha';

  @override
  String get searchDateWeek => 'Esta semana';

  @override
  String get searchSizeAny => 'Cualquier tamaño';

  @override
  String get searchSizeSmall => 'Pequeño';

  @override
  String get searchSizeLarge => 'Grande';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String get searchFirstResultsHint => 'Mostrando los primeros 200 resultados';

  @override
  String get trashEmptyAction => 'Vaciar papelera';

  @override
  String get trashEmptyConfirmTitle => '¿Vaciar papelera?';

  @override
  String trashEmptyConfirmBody(String items) {
    return '¿Eliminar $items permanentemente? Esto no se puede deshacer.';
  }

  @override
  String trashPurgeSelectedBody(int count) {
    return '¿Eliminar $count elementos permanentemente? Esto no se puede deshacer.';
  }

  @override
  String get trashEmptied => 'Papelera vaciada.';

  @override
  String get trashEmptyFailed => 'No se pudo vaciar la Papelera.';

  @override
  String trashDeletedCount(int count) {
    return 'Se eliminaron $count elementos.';
  }

  @override
  String get viewerActionsSyncNote => 'Los cambios se sincronizan con tu bóveda cifrada.';

  @override
  String get viewerDetailsFormat => 'Formato';

  @override
  String get viewerDetailsUnavailable => 'No disponible';

  @override
  String get viewerDetailsReading => 'Leyendo…';

  @override
  String get viewerDetailsDimensions => 'Dimensiones';

  @override
  String get viewerSettingsTitle => 'Ajustes del visor';

  @override
  String viewerThumbnailSemantics(int current, int total, String name) {
    return 'Mostrar imagen $current de $total, $name';
  }

  @override
  String get viewerSettingsTooltip => 'Ajustes del visor';

  @override
  String get viewerFilmstripTitle => 'Tira de miniaturas';

  @override
  String get viewerFilmstripBody => 'Muestra miniaturas cercanas encima de las acciones.';

  @override
  String get viewerAutoplayTitle => 'Reproducir videos automáticamente';

  @override
  String get viewerAutoplayBody => 'Inicia los videos en cuanto se abren.';

  @override
  String get viewerLoopTitle => 'Repetir videos';

  @override
  String get viewerLoopBody => 'Reinicia un video cuando termina.';

  @override
  String get viewerSettingsSaveFailed => 'No se pudieron guardar los ajustes del visor.';

  @override
  String get viewerFileStillSafeInVault => 'El archivo sigue a salvo en tu bóveda.';

  @override
  String get viewerNoMatches => 'Sin coincidencias';

  @override
  String get findPreviousMatch => 'Coincidencia anterior';

  @override
  String get findNextMatch => 'Siguiente coincidencia';

  @override
  String get viewerRotateTooltip => 'Girar';

  @override
  String get viewerMoreTooltip => 'Más';

  @override
  String get viewerOpenAsPlaintextTitle => '¿Abrir como texto plano?';

  @override
  String get viewerShareAsPlaintextTitle => '¿Compartir como texto plano?';

  @override
  String viewerPlaintextDialogBody(String name) {
    return '\"$name\" se descifrará en una copia temporal en texto plano en orbit-tmp para que otra app pueda usarla.';
  }

  @override
  String get documentDecreaseTextSize => 'Reducir tamaño del texto';

  @override
  String get documentIncreaseTextSize => 'Aumentar tamaño del texto';

  @override
  String get documentResetTextSize => 'Restablecer tamaño del texto';

  @override
  String get documentFindInDocument => 'Buscar en el documento';

  @override
  String get documentCloseFind => 'Cerrar búsqueda';

  @override
  String get pdfOnlyWebEmailLinks => 'Solo se pueden abrir enlaces web y de correo.';

  @override
  String get pdfOpenExternalLinkTitle => '¿Abrir enlace externo?';

  @override
  String get pdfOpenLinkFailed => 'No se pudo abrir el enlace.';

  @override
  String get pdfOutline => 'Esquema';

  @override
  String get pdfCloseOutline => 'Cerrar esquema';

  @override
  String get pdfUntitled => 'Sin título';

  @override
  String get pdfSearchPrompt => 'Escribe para buscar en este documento';

  @override
  String get pdfSearching => 'Buscando...';

  @override
  String pdfSearchingFound(int count) {
    return 'Buscando... $count encontrados';
  }

  @override
  String get pdfOpening => 'Abriendo PDF';

  @override
  String get pdfOpenFailedTitle => 'No se pudo abrir este PDF.';

  @override
  String get pdfPasswordNeededBody => 'Este PDF necesita una contraseña para abrirse. El archivo sigue a salvo en tu bóveda.';

  @override
  String get pdfSearchHint => 'Buscar en el documento';

  @override
  String get pdfCloseSearch => 'Cerrar búsqueda';

  @override
  String get pdfPreviousPage => 'Página anterior';

  @override
  String get pdfNextPage => 'Página siguiente';

  @override
  String get pdfGoToPage => 'Ir a la página';

  @override
  String pdfPageIndicator(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get pdfDayMode => 'Modo diurno';

  @override
  String get pdfNightMode => 'Modo nocturno';

  @override
  String get pdfPasswordRequired => 'Se requiere contraseña';

  @override
  String get pdfPasswordWrong => 'Esa contraseña no funcionó. Inténtalo de nuevo.';

  @override
  String get pdfPasswordProtected => 'Este PDF está protegido con contraseña.';

  @override
  String get pdfShowPassword => 'Mostrar contraseña';

  @override
  String get pdfHidePassword => 'Ocultar contraseña';

  @override
  String pdfPageRangeError(int count) {
    return 'Escribe una página del 1 al $count.';
  }

  @override
  String get pdfPageNumberLabel => 'Número de página';

  @override
  String get mediaNoFurtherDetails => 'No hay más detalles.';

  @override
  String get mediaPlaybackFailed => 'No se pudo reproducir.';

  @override
  String get mediaBackgroundStopped => 'Reproducción en segundo plano detenida';

  @override
  String get mediaPlayingInBackground => 'Reproduciendo en segundo plano';

  @override
  String get mediaBackgroundUnavailable => 'Reproducción en segundo plano no disponible';

  @override
  String get mediaTracksTitle => 'Audio y subtítulos';

  @override
  String get mediaSubtitles => 'Subtítulos';

  @override
  String get mediaTracksOff => 'Ninguno';

  @override
  String get mediaNoEmbeddedTracks => 'No hay pistas integradas.';

  @override
  String get mediaPlaybackDetails => 'Detalles de reproducción';

  @override
  String get mediaOpening => 'Abriendo contenido multimedia';

  @override
  String mediaCannotPlay(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Este $_temp0 no puede reproducir este archivo.';
  }

  @override
  String get mediaUnlockControls => 'Desbloquear controles';

  @override
  String get mediaLockControls => 'Bloquear controles';

  @override
  String get mediaBack10Seconds => 'Retroceder 10 segundos';

  @override
  String get mediaForward10Seconds => 'Avanzar 10 segundos';

  @override
  String get mediaMute => 'Silenciar';

  @override
  String get mediaUnmute => 'Activar sonido';

  @override
  String get mediaPictureInPicture => 'Imagen en imagen';

  @override
  String get mediaExitFullscreen => 'Salir de pantalla completa';

  @override
  String get mediaFullscreen => 'Pantalla completa';

  @override
  String get mediaReplay => 'Reproducir de nuevo';

  @override
  String get mediaPlay => 'Reproducir';

  @override
  String get mediaStopBackground => 'Detener reproducción en segundo plano';

  @override
  String get mediaPlayInBackground => 'Reproducir en segundo plano';

  @override
  String get mediaPlaybackSpeed => 'Velocidad de reproducción';

  @override
  String get mediaFitContain => 'Contener';

  @override
  String get mediaFitCover => 'Cubrir';

  @override
  String get mediaFitFill => 'Rellenar';

  @override
  String mediaFitHint(String fit) {
    return 'Ajuste: $fit';
  }

  @override
  String mediaVideoFitTooltip(String fit) {
    return 'Ajuste de vídeo: $fit';
  }

  @override
  String mediaVolumeHint(int percent) {
    return 'Volumen $percent%';
  }

  @override
  String mediaBrightnessHint(int percent) {
    return 'Brillo $percent%';
  }

  @override
  String get mediaOrientationTooltip => 'Orientación de pantalla';

  @override
  String get mediaOrientationAuto => 'Girar automáticamente';

  @override
  String get mediaOrientationPortrait => 'Vertical';

  @override
  String get mediaOrientationLandscape => 'Horizontal';

  @override
  String mediaOrientationHint(String mode) {
    return 'Orientación: $mode';
  }

  @override
  String get lockUnlockTitle => 'Desbloquear Orbit';

  @override
  String get lockSubtitle => 'Orbit está bloqueado';

  @override
  String get lockDescription => 'Verifica el bloqueo de pantalla para abrir tu bóveda.';

  @override
  String get lockScreenBody => 'Verifica el bloqueo de pantalla para acceder a tu bóveda.';

  @override
  String get lockAuthCanceled => 'Autenticación cancelada. Inténtalo de nuevo.';

  @override
  String get settingsAppLockSaveFailed => 'No se pudo guardar la configuración del bloqueo de la app.';

  @override
  String settingsAppLockNoScreenLock(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Primero configura un bloqueo de pantalla en tu $_temp0.';
  }

  @override
  String get settingsAppLockEnableTitle => 'Activar bloqueo de la app';

  @override
  String get settingsAppLockConfirmSubtitle => 'Confirma tu bloqueo de pantalla';

  @override
  String get settingsAppLockConfirmDescription => 'Orbit pedirá tu bloqueo de pantalla para abrirse.';

  @override
  String get settingsAppLockVerifyFailed => 'No se pudo verificar tu bloqueo de pantalla.';

  @override
  String get settingsAppLockTitle => 'Bloqueo de la app';

  @override
  String get settingsAppLockSubtitle => 'Pedir tu bloqueo de pantalla para abrir Orbit';

  @override
  String get settingsBlockScreenshotsTitle => 'Bloquear capturas de pantalla';

  @override
  String get settingsBlockScreenshotsSubtitle => 'Oculta Orbit en capturas de pantalla y apps recientes';

  @override
  String get settingsLockAfter => 'Bloquear tras';

  @override
  String get settingsLockImmediately => 'Inmediatamente';

  @override
  String get settingsLockOneMinute => '1 minuto';

  @override
  String get settingsLockFiveMinutes => '5 minutos';

  @override
  String get settingsDataPrivacySection => 'Datos y privacidad';

  @override
  String get settingsColorSchemeLabel => 'Esquema de color';

  @override
  String get settingsAccentLabel => 'Acento';

  @override
  String get settingsAccentOrbitBlue => 'Azul Orbit';

  @override
  String get settingsAccentDynamic => 'Dinámico';

  @override
  String get settingsOpenSourceSection => 'Código abierto y legal';

  @override
  String get settingsSecurityLockOn => 'Activado';

  @override
  String get settingsSecurityLockOff => 'Desactivado';

  @override
  String get settingsBackupStatusConnected => 'Telegram';

  @override
  String get settingsBackupStatusWifi => 'Wi-Fi';

  @override
  String get settingsBackupStatusLocal => 'Local';

  @override
  String settingsOcrShortSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Reconoce texto en fotos y PDF en este $_temp0. Nada sale de tu dispositivo.';
  }

  @override
  String settingsVersionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get librarySortTooltip => 'Ordenar';

  @override
  String get librarySortDate => 'Fecha';

  @override
  String get librarySortAscending => 'Ascendente';

  @override
  String get librarySortDescending => 'Descendente';

  @override
  String get librarySortFoldersFirst => 'Carpetas primero';

  @override
  String get libraryFilterTooltip => 'Filtrar por tipo';

  @override
  String get libraryDragToMoveHint => 'Arrastra a una carpeta para mover';

  @override
  String get shareFoldersUnsupported => 'No se pueden compartir carpetas.';

  @override
  String get shareLimitExceeded => 'Puedes compartir hasta 50 archivos a la vez.';

  @override
  String get shareOrbitFilesTitle => 'Compartir archivos de Orbit';

  @override
  String get sharePrepareFailed => 'No se pudo preparar ese archivo para compartir.';

  @override
  String trashDeletedOn(String date) {
    return 'Eliminado el $date';
  }

  @override
  String get homeFoldersTitle => 'Carpetas';

  @override
  String get welcomeSlide2Title => 'Tu nube. Sin intermediarios.';

  @override
  String welcomeSlide2Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Tus archivos viven en tu propio canal privado de Telegram, cifrados antes de salir de tu $_temp0.';
  }

  @override
  String get welcomeSlide3Title => 'Solo tú tienes la llave';

  @override
  String welcomeSlide3Body(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'dispositivo',
        'pc': 'dispositivo',
        'other': 'teléfono',
      },
    );
    return 'Guarda tus 24 palabras una vez para abrir tu bóveda en cualquier $_temp0. Nadie más puede restablecerlas.';
  }

  @override
  String welcomeSlideIndicator(int current, int total) {
    return 'Diapositiva $current de $total';
  }

  @override
  String transfersSummaryLive(int active, int total) {
    return '$active/$total activos';
  }

  @override
  String transfersSummaryQueued(int count) {
    return '$count en cola';
  }

  @override
  String transfersSummaryIssue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con error',
      one: '1 con error',
    );
    return '$_temp0';
  }

  @override
  String transfersSummaryDone(int count) {
    return '$count listos';
  }

  @override
  String transfersRateLimitCooldown(int seconds) {
    return 'Telegram pidió a Orbit pausar · reanudando en ${seconds}s';
  }

  @override
  String get transfersRateLimitHardPaused => 'La sincronización con Telegram se pausó automáticamente para proteger tu cuenta tras un límite de velocidad largo o repetido. Espera unos minutos antes de reanudar.';

  @override
  String get transfersRateLimitResume => 'Reanudar';

  @override
  String get telegramCredentialsGuidedSubtitle => 'Configuración única (~60 segundos). Crea tu propia clave API gratuita de Telegram para que tu bóveda funcione solo bajo tu cuenta.';

  @override
  String get telegramGuideStep1Title => 'Abre la página de desarrolladores de Telegram';

  @override
  String get telegramGuideStep1Body => 'Inicia sesión con tu número de teléfono y toca API development tools.';

  @override
  String get telegramGuideStep2Title => 'Crea una clave de app gratuita';

  @override
  String get telegramGuideStep2Body => 'Escribe cualquier título de app y nombre corto (como OrbitVault), elige Android, deja la URL en blanco y toca Create application.';

  @override
  String get telegramGuideStep3Title => 'Copia y vuelve a Orbit';

  @override
  String get telegramGuideStep3Body => 'Copia tu App api_id y App api_hash (incluso ambas líneas juntas) y vuelve: Orbit los rellena automáticamente.';

  @override
  String get telegramPasteFromClipboard => 'Pegar del portapapeles';

  @override
  String get telegramClipboardNothingFound => 'No se encontró ningún API ID ni API hash de 32 caracteres en el portapapeles. Cópialos de my.telegram.org e inténtalo de nuevo.';

  @override
  String get telegramApiHashInvalidLength => 'El API hash debe tener 32 letras y números.';

  @override
  String get telegramRiskNotice => 'Usar tu propia clave mantiene tu cuenta aislada del tráfico compartido. Telegram es un backend no oficial, por lo que se recomienda usar una cuenta secundaria y mantener otra copia de seguridad.';

  @override
  String get settingsTelegramByoTitle => 'Usa tu propia clave API de Telegram';

  @override
  String get settingsTelegramByoBody => 'Las claves compartidas agrupan el tráfico de todos los usuarios de Orbit, lo que aumenta el riesgo de límites de velocidad y suspensiones y puede detener la sincronización si se limitan o revocan. Tu propia clave gratuita de my.telegram.org aísla tu cuenta y mantiene la sincronización bajo tu control. Tus archivos y tu canal Orbit Vault nunca se eliminan: solo confirmas tu código telefónico una vez.';

  @override
  String get settingsTelegramByoAction => 'Cambiar a mi propia clave';

  @override
  String get settingsTelegramByoConfirmTitle => '¿Cambiar a tu propia clave API?';

  @override
  String get settingsTelegramByoConfirmBody => 'Las claves personales son más seguras que las compartidas porque tu tráfico nunca se mezcla con el de otros usuarios de Orbit. Tus archivos y tu canal Orbit Vault permanecen intactos: solo confirmas tu código telefónico una vez.';

  @override
  String get settingsTelegramByoConfirmAction => 'Continuar';

  @override
  String get settingsTelegramPersonalKeyTitle => 'Clave API personal de Telegram';

  @override
  String settingsTelegramPersonalKeySubtitle(String lastFour) {
    return 'Usando tu propia clave · API ID ···$lastFour';
  }

  @override
  String get settingsTelegramChangeKeyAction => 'Cambiar clave';

  @override
  String get settingsTelegramSwitchFailed => 'No se pudo cambiar tu clave API de Telegram. Tu bóveda y archivos existentes no han cambiado. Inténtalo de nuevo.';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorEnterName => 'Introduce un nombre.';

  @override
  String get errorFolderInsideItself => 'Una carpeta no puede colocarse dentro de sí misma.';

  @override
  String get errorChooseLiveFolder => 'Elige como destino una carpeta que siga en uso.';

  @override
  String get errorExportInsideApp => 'Elige una carpeta de exportación fuera de los datos de Orbit.';

  @override
  String get errorOnlyTrashPurged => 'Solo se pueden eliminar definitivamente los elementos de la papelera.';

  @override
  String get errorStagedFileMissing => 'Falta el archivo preparado para subir.';

  @override
  String get errorDestinationGone => 'Esa carpeta de destino ya no existe.';

  @override
  String get errorFileChanged => 'El archivo cambió mientras se añadía.';

  @override
  String get errorFileGone => 'Ese archivo ya no existe.';

  @override
  String get errorItemGone => 'Ese elemento ya no existe.';

  @override
  String get errorNoStoredContent => 'Este archivo no tiene contenido guardado.';

  @override
  String get errorTypeNotPlayable => 'Este tipo de archivo no se puede reproducir.';

  @override
  String errorFileOverLimit(String limit) {
    return 'Ese archivo supera el límite de $limit.';
  }

  @override
  String errorFilesOverLimit(String limit) {
    return 'Esos archivos superan el límite de $limit.';
  }

  @override
  String errorTooManyParts(String limit) {
    return 'Ese archivo necesita más de $limit partes.';
  }

  @override
  String errorZipTooLarge(String limit) {
    return 'El archivo comprimido supera los $limit.';
  }

  @override
  String errorZipExpandsTooLarge(String limit) {
    return 'El archivo comprimido ocupa más de $limit al extraerse.';
  }

  @override
  String errorZipEntryTooLarge(String limit) {
    return 'El elemento supera los $limit.';
  }

  @override
  String errorZipTooManyEntries(String limit) {
    return 'El archivo comprimido tiene más de $limit elementos.';
  }

  @override
  String get errorZipInvalid => 'Este no es un archivo ZIP válido.';

  @override
  String get errorZipEncrypted => 'No se admiten archivos ZIP cifrados.';

  @override
  String get errorZipSymlink => 'No se admiten enlaces simbólicos.';

  @override
  String errorZipUnsafePath(String path) {
    return 'Ruta no segura omitida: $path';
  }

  @override
  String get errorCompressNothing => 'Selecciona al menos un elemento para comprimir.';

  @override
  String get errorCompressItemGone => 'Un elemento seleccionado ya no existe.';

  @override
  String errorCompressTooLarge(String limit) {
    return 'Los archivos seleccionados superan los $limit.';
  }

  @override
  String get bootstrapFailureVaultFolderReconnect => 'No se encontró la carpeta de la bóveda. Vuelve a conectarla o restáurala e inténtalo de nuevo.';

  @override
  String get updateErrorDownload => 'No se pudo descargar la actualización.';

  @override
  String get updateErrorFileGone => 'La actualización descargada ya no está disponible.';

  @override
  String get updateErrorInstaller => 'No se pudo iniciar el instalador.';

  @override
  String get updateErrorVerify => 'No se pudo verificar la actualización.';

  @override
  String get transferFailed => 'La transferencia falló.';

  @override
  String transferFloodWait(int seconds) {
    return 'Telegram pidió esperar $seconds s.';
  }

  @override
  String get transferNotificationTitle => 'Orbit está transfiriendo';

  @override
  String transferNotificationProgress(int percent) {
    return '$percent % completado';
  }

  @override
  String get transferNotificationChannel => 'Se muestra mientras hay una importación en curso.';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutes(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String dateDayMonth(String weekday, int day, String month) {
    return '$weekday, $day $month';
  }

  @override
  String dateDayMonthYear(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String dateMonthYear(String month, int year) {
    return '$month $year';
  }

  @override
  String mediaTrackNumber(int number) {
    return 'Pista $number';
  }

  @override
  String get previewPasswordTitle => 'Este documento está protegido con contraseña';

  @override
  String get previewPasswordBody => 'Quita la contraseña para previsualizarlo.';

  @override
  String previewDetected(String format) {
    return 'Se detectó $format por el contenido del archivo.';
  }

  @override
  String get previewFileEmpty => 'Este archivo está vacío.';

  @override
  String get previewSvgSource => 'Se muestra el código fuente SVG.';

  @override
  String previewFirstOf(String shown, String total) {
    return 'Se muestran los primeros $shown de $total.';
  }

  @override
  String previewTruncated(int count) {
    return 'Vista previa recortada a $count caracteres.';
  }

  @override
  String get previewUnavailable => 'Vista previa no disponible para este formato';

  @override
  String previewHexFirst(int count) {
    return 'Se muestran los primeros $count bytes en hexadecimal.';
  }

  @override
  String get previewHexHeader => 'Vista hexadecimal de la cabecera del archivo.';

  @override
  String get previewFileTooLarge => 'Este archivo es demasiado grande para previsualizarlo.';

  @override
  String get previewDocumentTooLarge => 'Este documento es demasiado grande para previsualizarlo.';

  @override
  String get previewTooManyParts => 'Este archivo tiene demasiadas partes para previsualizarlo.';

  @override
  String get previewDamaged => 'No se pudo leer este documento. Puede estar dañado.';

  @override
  String get previewReadDocumentFailed => 'No se pudo leer este documento.';

  @override
  String get previewReadWordFailed => 'No se pudo leer este documento de Word.';

  @override
  String get previewReadSpreadsheetFailed => 'No se pudo leer esta hoja de cálculo.';

  @override
  String get previewReadPresentationFailed => 'No se pudo leer esta presentación.';

  @override
  String get previewReadBookFailed => 'No se pudo leer este libro.';

  @override
  String get previewNoText => 'No se encontró texto legible.';

  @override
  String get previewNoTextLegacy => 'No se encontró texto legible en este archivo antiguo.';

  @override
  String get previewNoTextPresentation => 'No se encontró texto legible en esta presentación.';

  @override
  String get previewLegacyPartial => 'Los formatos antiguos solo se pueden previsualizar parcialmente.';

  @override
  String get previewLegacyParsed => 'Formato antiguo. Se muestra el texto extraído. Pueden faltar el formato y los elementos multimedia.';

  @override
  String get previewLegacyRecovered => 'Formato antiguo. Se muestra el texto recuperado. Pueden faltar el formato y parte del contenido.';

  @override
  String previewSlidesLimit(int count) {
    return 'Solo se extrajeron las primeras $count diapositivas.';
  }

  @override
  String previewSectionsLimit(int count) {
    return 'Solo se extrajeron las primeras $count secciones.';
  }

  @override
  String get previewCellsOmitted => 'Se omitieron algunas hojas, filas o celdas.';

  @override
  String get previewContentOmitted => 'Se omitió parte del contenido.';

  @override
  String get previewBinaryWorkbook => 'Extracción de texto de un libro binario. Puede faltar parte del contenido.';

  @override
  String previewSheetName(int number) {
    return 'Hoja $number';
  }

  @override
  String localVaultCreate(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Crear una bóveda en este $_temp0';
  }

  @override
  String get localVaultBody => 'Tus archivos se cifran y se guardan en la carpeta que elijas.';

  @override
  String get syncTitle => 'Sincronizar con Telegram';

  @override
  String syncSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Guarda una copia cifrada de tus archivos y carpetas en tu propio canal privado de Telegram. Tus archivos se quedan en este $_temp0.';
  }

  @override
  String syncOffNote(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Sin sincronización, la única copia está en este $_temp0. Puedes activarla más tarde en Ajustes.';
  }

  @override
  String get syncStatusOff => 'Desactivada';

  @override
  String get syncStatusNotConnected => 'Telegram no conectado';

  @override
  String get syncStatusPaused => 'En pausa';

  @override
  String get syncStatusSyncing => 'Sincronizando';

  @override
  String get syncStatusWaiting => 'En espera';

  @override
  String get syncStatusAttention => 'Requiere atención';

  @override
  String get syncStatusUpToDate => 'Al día';

  @override
  String syncLast(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String syncFirstWarning(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Hasta que termine la primera sincronización, perder este $_temp0 significa perder tus archivos. La frase de recuperación por sí sola no puede devolvértelos.';
  }

  @override
  String get syncWaitingBody => 'Orbit lo intentará de nuevo automáticamente.';

  @override
  String get syncNotConnectedBody => 'No se sube nada hasta que inicies sesión.';

  @override
  String get syncProblemConnection => 'Orbit no pudo acceder a tu cuenta de Telegram. Comprueba tu conexión o vuelve a iniciar sesión.';

  @override
  String syncProblemElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Esta bóveda se modificó en otro dispositivo. La sincronización se detuvo para no perder esos cambios. Tus archivos en este $_temp0 están a salvo.';
  }

  @override
  String syncProblemUpload(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Las subidas siguen fallando. Tus archivos en este $_temp0 están a salvo y Orbit seguirá intentándolo.';
  }

  @override
  String get syncConnect => 'Conectar';

  @override
  String get syncPause => 'Pausar';

  @override
  String get syncResume => 'Reanudar';

  @override
  String get syncOnConfirmTitle => '¿Sincronizar esta bóveda con Telegram?';

  @override
  String get syncOffTitle => '¿Desactivar la sincronización?';

  @override
  String syncOffBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Tus archivos se quedan en este $_temp0. La copia en Telegram también se queda, pero dejará de actualizarse.';
  }

  @override
  String get syncOffKeep => 'Conservar copia';

  @override
  String get syncOffDelete => 'Eliminar copia';

  @override
  String get syncDeleteTitle => '¿Eliminar la copia de Telegram?';

  @override
  String syncDeleteBody(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Esto elimina definitivamente la copia cifrada de Telegram. La única copia que queda está en este $_temp0.';
  }

  @override
  String get syncDeleted => 'Copia de Telegram eliminada.';

  @override
  String get syncDeleteFailed => 'La sincronización está desactivada, pero no se pudo eliminar la copia de Telegram. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get syncDeleteCopy => 'Eliminar la copia de Telegram';

  @override
  String keepLocalTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Guardar los archivos en este $_temp0';
  }

  @override
  String keepLocalSubtitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Descarga todo para que la copia principal esté en este $_temp0. Después podrás activar o desactivar la sincronización.';
  }

  @override
  String keepLocalConfirmTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return '¿Guardar los archivos en este $_temp0?';
  }

  @override
  String keepLocalConfirmBody(String device, String size) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Orbit descargará $size de archivos cifrados en la carpeta de tu bóveda y los comprobará. Tu frase de recuperación y la copia de Telegram se conservan, y la sincronización quedará activada.\n\nDespués, modifica la bóveda solo en este $_temp0. Los cambios hechos en otro dispositivo no llegarán aquí y detendrán la sincronización.';
  }

  @override
  String get keepLocalAction => 'Descargar';

  @override
  String get keepLocalProgressTitle => 'Descargando tu bóveda';

  @override
  String get keepLocalProgressBody => 'Mantén Orbit abierto. Si lo detienes, tu bóveda se queda como está y puedes continuar más tarde. Orbit se recarga al terminar.';

  @override
  String get keepLocalPreparing => 'Comprobando tu bóveda...';

  @override
  String get keepLocalStop => 'Detener';

  @override
  String get keepLocalStopped => 'Descarga detenida. Tu bóveda no ha cambiado.';

  @override
  String get keepLocalUnfinished => 'Primero termina o cancela las subidas en Transferencias y vuelve a intentarlo.';

  @override
  String keepLocalElsewhere(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'La lista de archivos de Telegram no coincide con la de este $_temp0, quizá porque otro dispositivo modificó la bóveda. No se ha cambiado nada.';
  }

  @override
  String get keepLocalFailed => 'No se pudo terminar la descarga. Tu bóveda no ha cambiado. Comprueba tu conexión y el espacio libre, y vuelve a intentarlo para continuar.';

  @override
  String get macHome => 'Inicio';

  @override
  String get macForward => 'Adelante';

  @override
  String get macShowSidebar => 'Mostrar barra lateral';

  @override
  String get macHideSidebar => 'Ocultar barra lateral';

  @override
  String get macAdd => 'Añadir';

  @override
  String get macMenuFile => 'Archivo';

  @override
  String get macMenuEdit => 'Edición';

  @override
  String get macMenuView => 'Visualización';

  @override
  String get macMenuGo => 'Ir';

  @override
  String get macMenuWindow => 'Ventana';

  @override
  String get macMoveTo => 'Mover a…';

  @override
  String get macCopyTo => 'Copiar en…';

  @override
  String get macMoveToTrash => 'Mover a la Papelera';

  @override
  String get macDeselectAll => 'Deseleccionar todo';

  @override
  String get macToggleSidebar => 'Mostrar u ocultar barra lateral';

  @override
  String get macEnclosingFolder => 'Carpeta contenedora';

  @override
  String get macRedo => 'Rehacer';

  @override
  String get macCut => 'Cortar';

  @override
  String get macPaste => 'Pegar';

  @override
  String get macMenuHelp => 'Ayuda';

  @override
  String get macShortcutsTitle => 'Atajos de teclado';

  @override
  String get macHelpSelecting => 'Selección';

  @override
  String get macHelpFiles => 'Archivos y carpetas';

  @override
  String get macHelpWindow => 'Ventana';

  @override
  String get macHelpSelectOne => 'Seleccionar un elemento';

  @override
  String get macHelpSelectRange => 'Seleccionar un rango';

  @override
  String get macHelpSelectMore => 'Añadir o quitar un elemento';

  @override
  String get macHelpSelectBox => 'Seleccionar con un recuadro';

  @override
  String get macHelpMoveSelection => 'Mover la selección';

  @override
  String get macHelpExtendSelection => 'Ampliar la selección';

  @override
  String get macHelpMoreActions => 'Más acciones';

  @override
  String get macHelpClick => 'Clic';

  @override
  String get macHelpDoubleClick => 'Doble clic';

  @override
  String get macHelpShiftClick => 'Mayúsculas + clic';

  @override
  String get macHelpCommandClick => 'Comando + clic';

  @override
  String get macHelpRightClick => 'Clic derecho';

  @override
  String get macHelpDrag => 'Arrastrar desde un espacio vacío';

  @override
  String get macFilterFolders => 'Filtrar carpetas';

  @override
  String macAddingFiles(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Añadiendo $_temp0 · $percent%';
  }

  @override
  String get detailsBackup => 'Copia de seguridad';

  @override
  String get backupOnTelegram => 'En Telegram';

  @override
  String get backupWaiting => 'Pendiente de subir';

  @override
  String backupLocalOnly(String device) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'mac': 'Mac',
        'pc': 'PC',
        'other': 'teléfono',
      },
    );
    return 'Solo en este $_temp0';
  }

  @override
  String get macCompressing => 'Comprimiendo…';

  @override
  String get macDeletingRemote => 'Eliminando de Telegram…';

  @override
  String get macDeleteWaiting => 'En espera para eliminar de Telegram';

  @override
  String get macDeleteKept => 'Los archivos eliminados se conservaron en Telegram porque otro dispositivo cambió esta bóveda';

  @override
  String get trashDeleteRemoteNote => 'También se elimina la copia cifrada de Telegram. Tu frase de recuperación no puede recuperarla.';

  @override
  String get macSyncOff => 'La sincronización está desactivada';

  @override
  String macSyncProgress(int done, int total) {
    return 'Sincronizando $done de $total';
  }

  @override
  String macUndoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': 'Deshacer mover',
        'copy': 'Deshacer copiar',
        'rename': 'Deshacer cambiar nombre',
        'trash': 'Deshacer mover a la Papelera',
        'newFolder': 'Deshacer nueva carpeta',
        'other': 'Deshacer',
      },
    );
    return '$_temp0';
  }

  @override
  String macRedoNamed(String action) {
    String _temp0 = intl.Intl.selectLogic(
      action,
      {
        'move': 'Rehacer mover',
        'copy': 'Rehacer copiar',
        'rename': 'Rehacer cambiar nombre',
        'trash': 'Rehacer mover a la Papelera',
        'newFolder': 'Rehacer nueva carpeta',
        'other': 'Rehacer',
      },
    );
    return '$_temp0';
  }

  @override
  String get macUndone => 'Se deshizo.';

  @override
  String get macRedone => 'Se rehízo.';

  @override
  String get macUndoFailed => 'No funcionó. No se cambió nada.';

  @override
  String get macDuplicate => 'Duplicar';

  @override
  String macDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se duplicaron $count elementos.',
      one: 'Se duplicó 1 elemento.',
    );
    return '$_temp0';
  }

  @override
  String get macMoveHere => 'Mover aquí';

  @override
  String get macNothingToPaste => 'Primero copia archivos en Orbit o en el Finder y luego pega.';

  @override
  String get macHelpDragMove => 'Arrastrar a una carpeta';

  @override
  String get macHelpDragCopy => 'Opción + arrastrar';

  @override
  String get errorPlacesChanged => 'Estos elementos cambiaron desde entonces, así que no se cambió nada.';

  @override
  String get errorFolderNotEmpty => 'Esta carpeta ahora contiene elementos, así que se conservó.';

  @override
  String clashTitle(String name) {
    return '«$name» ya existe';
  }

  @override
  String clashBody(String folder) {
    return 'Ya hay un elemento con este nombre en $folder.';
  }

  @override
  String get clashReplaceNote => 'Reemplazar mueve el elemento existente a la Papelera.';

  @override
  String get clashMergeNote => 'Combinar reúne todo en una carpeta. Los archivos con el mismo nombre se conservan ambos.';

  @override
  String get clashKeepBoth => 'Conservar ambos';

  @override
  String get clashReplace => 'Reemplazar';

  @override
  String get clashMerge => 'Combinar';

  @override
  String get clashSkip => 'Omitir';

  @override
  String clashApplyAll(int count) {
    return 'Aplicar a todos (quedan $count)';
  }

  @override
  String get errorNameTaken => 'Ese nombre ya se usa en esta carpeta.';

  @override
  String get renameExtensionTitle => '¿Cambiar la extensión?';

  @override
  String renameExtensionBody(String name) {
    return 'El archivo se llamará «$name». Es posible que ya no se abra.';
  }

  @override
  String get renameExtensionKeep => 'Conservar extensión';

  @override
  String get renameExtensionChange => 'Cambiar';

  @override
  String macRenameTitle(int count) {
    return 'Cambiar el nombre de $count elementos';
  }

  @override
  String get macRenameReplaceMode => 'Reemplazar texto';

  @override
  String get macRenameAddMode => 'Añadir texto';

  @override
  String get macRenameNumberMode => 'Numerar';

  @override
  String get macRenameFind => 'Buscar';

  @override
  String get macRenameWith => 'Reemplazar por';

  @override
  String get macRenameBefore => 'Antes del nombre';

  @override
  String get macRenameAfter => 'Después del nombre';

  @override
  String get macRenameBase => 'Nombre';

  @override
  String get macRenameProblem => 'Algunos nombres están vacíos o ya se usan.';

  @override
  String get trashSearchHint => 'Buscar en la Papelera';

  @override
  String get trashFolderEmpty => 'Esta carpeta está vacía.';

  @override
  String trashTotalSize(String size) {
    return 'Tamaño total: $size.';
  }

  @override
  String get trashRestoreAskTitle => '¿Dónde debe ir?';

  @override
  String get trashRestoreInTrash => 'La carpeta original también está en la Papelera.';

  @override
  String get trashRestoreGone => 'La carpeta original ya no existe.';

  @override
  String get trashRestoreFolderToo => 'Restaurar también la carpeta';

  @override
  String get trashRestoreChoose => 'Elegir una carpeta…';

  @override
  String get trashRestoreTo => 'Restaurar en';

  @override
  String get trashDateDeleted => 'Fecha de eliminación';

  @override
  String get macImportPreparing => 'Preparando la importación…';

  @override
  String macImportProgress(int done, int total) {
    return 'Importando $done de $total';
  }

  @override
  String macImportPaused(int done, int total) {
    return 'Importación en pausa · $done de $total';
  }

  @override
  String get macImportCancel => 'Cancelar importación';

  @override
  String get macImportTitle => '¿Importar estos archivos?';

  @override
  String macImportTooLarge(int count) {
    return 'Superan el límite de 4 GB y se omitirán: $count';
  }

  @override
  String macImportDuplicates(int count) {
    return 'Omitir archivos que ya están en la bóveda ($count)';
  }

  @override
  String macImportNoSpace(String needed, String free) {
    return 'No hay espacio suficiente. Se necesitan $needed y hay $free libres.';
  }

  @override
  String get macImportNothing => 'No hay nada que importar aquí.';

  @override
  String macImportDone(int count) {
    return 'Archivos añadidos: $count';
  }

  @override
  String macImportStopped(int count) {
    return 'Importación detenida. Archivos añadidos: $count';
  }

  @override
  String get macImportFailedTitle => 'Algunos archivos no se importaron';

  @override
  String get macImportLink => 'Los enlaces no se importan.';

  @override
  String get macImportChoose => 'Elige archivos o carpetas para importar. Los originales no se mueven.';

  @override
  String get errorDiskFull => 'No hay espacio libre suficiente.';

  @override
  String get macExport => 'Exportar';

  @override
  String get macExportMessage => 'Elige dónde guardar. Los archivos exportados no están cifrados.';

  @override
  String macExporting(int done, int total) {
    return 'Exportando $done de $total';
  }

  @override
  String macExportDone(int count) {
    return 'Archivos exportados: $count';
  }

  @override
  String macExportStopped(int count) {
    return 'Exportación detenida. Archivos exportados: $count';
  }

  @override
  String get macExportFailedTitle => 'Algunos archivos no se exportaron';

  @override
  String get clashOverwriteNote => 'Reemplazar sobrescribe el archivo existente. No se puede deshacer.';

  @override
  String get transfersClearCompleted => 'Borrar transferencias completadas';

  @override
  String get transfersClearFailed => 'No se pudo borrar la lista.';
}
