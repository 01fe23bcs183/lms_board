/// App string constants
class AppStrings {
  AppStrings._();

  // App Info
  static const String appName = 'LMS Board';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Smart Learning, Simplified';

  // Splash Screen
  static const String loading = 'Loading...';
  static const String detectingUsb = 'Detecting USB...';
  static const String validatingLicense = 'Validating License...';
  static const String loadingContent = 'Loading Content...';

  // Error Messages
  static const String errorNoUsb = 'No USB Drive Detected';
  static const String errorNoUsbDesc =
      'Please insert the authorized USB drive to access content.';
  static const String errorInvalidUsb = 'Invalid USB Drive';
  static const String errorInvalidUsbDesc =
      'This USB drive is not authorized for this board.';
  static const String errorExpired = 'License Expired';
  static const String errorExpiredDesc =
      'Your content license has expired. Please contact your administrator.';
  static const String errorUnauthorizedBoard = 'Unauthorized Board';
  static const String errorUnauthorizedBoardDesc =
      'This USB is not authorized to work with this board.';
  static const String errorCorruptedData = 'Corrupted Data';
  static const String errorCorruptedDataDesc =
      'The content data appears to be corrupted. Please contact support.';

  // Navigation Labels
  static const String home = 'Home';
  static const String boards = 'Boards';
  static const String mediums = 'Mediums';
  static const String classes = 'Classes';
  static const String subjects = 'Subjects';
  static const String chapters = 'Chapters';
  static const String content = 'Content';
  static const String settings = 'Settings';
  static const String about = 'About';

  // Selection Prompts
  static const String selectBoard = 'Select Board';
  static const String selectMedium = 'Select Medium';
  static const String selectClass = 'Select Class';
  static const String selectSubject = 'Select Subject';
  static const String selectChapter = 'Select Chapter';

  // Content Types
  static const String pdf = 'PDF';
  static const String video = 'Video';
  static const String youtube = 'YouTube';
  static const String url = 'Web Link';

  // USB Status
  static const String usbConnected = 'USB Connected';
  static const String usbDisconnected = 'USB Disconnected';
  static const String licenseValid = 'License Valid';
  static const String licenseExpiringSoon = 'License Expiring Soon';
  static const String daysRemaining = 'days remaining';

  // Buttons
  static const String retry = 'Retry';
  static const String goBack = 'Go Back';
  static const String exit = 'Exit';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
}
