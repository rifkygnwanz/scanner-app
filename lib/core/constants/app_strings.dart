abstract final class AppStrings {
  // App
  static const appName = 'QR Scanner';

  // Splash
  static const splashTagline = 'Scan anything, instantly.';

  // Permission
  static const permissionTitle = 'Camera Access Required';
  static const permissionSubtitle =
      'To scan barcodes and QR codes, we need access to your camera. '
      'Your camera is only used for scanning — never recorded or stored.';
  static const permissionAllow = 'Allow Camera';
  static const permissionOpenSettings = 'Open Settings';
  static const permissionDeniedTitle = 'Camera Access Denied';
  static const permissionDeniedSubtitle =
      'Camera permission was denied. Please enable it in your device settings to use the scanner.';
  static const permissionPermanentlyDeniedSubtitle =
      'Camera access is permanently blocked. Open Settings to enable it manually.';

  // Scan
  static const scanTitle = 'QR Scanner';
  static const scanHint = 'Point camera at a barcode or QR code';
  static const scanFlashOn = 'Flash On';
  static const scanFlashOff = 'Flash Off';
  static const scanGallery = 'Scan from Gallery';
  static const scanNoResult = 'No barcode found in selected image.';
  static const scanCameraError = 'Camera could not be started.';
  static const scanCameraErrorAction = 'Retry';

  // Result sheet
  static const resultTitle = 'Scan Result';
  static const resultOpen = 'Open';
  static const resultCopy = 'Copy';
  static const resultCopied = 'Copied to clipboard!';
  static const resultClose = 'Done';

  // History
  static const historyTitle = 'Scan History';
  static const historyEmpty = 'No scans yet';
  static const historyEmptySubtitle = 'Your scan history will appear here.';
  static const historyCopy = 'Copy';
  static const historyDelete = 'Delete';
  static const historyDeleted = 'Scan deleted.';
  static const historyUndo = 'Undo';

  // General
  static const retry = 'Retry';
  static const errorGeneric = 'Something went wrong. Please try again.';

  // Rate us
  static const rateUsTitle = 'Enjoying QR Scanner?';
  static const rateUsSubtitle =
      'If you find this app useful, please take a moment to rate us. '
      'It helps us keep improving!';
  static const rateUsButton = 'Rate on Store';
  static const rateUsLater = 'Maybe Later';
  static const rateUsAndroidUrl =
      'https://play.google.com/store/apps/details?id=com.scanner.simple';
  static const rateUsIosUrl = 'https://apps.apple.com/app/id000000000';
}
