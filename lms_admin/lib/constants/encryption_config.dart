/// Encryption configuration - MUST MATCH THE LMS BOARD APP!
/// Any changes here must be reflected in the LMS Board app
class EncryptionConfig {
  EncryptionConfig._();

  /// Master salt used for key derivation
  /// This is combined with board ID to create unique keys
  /// IMPORTANT: Keep this secret and identical in both apps
  static const String masterSalt = 'LMS_BOARD_2024_SECURE_SALT_v1';

  /// AES key length in bytes (256 bits = 32 bytes)
  static const int keyLength = 32;

  /// IV length in bytes (128 bits = 16 bytes for AES)
  static const int ivLength = 16;

  /// File extension for encrypted files
  static const String encryptedExtension = '.enc';

  /// License file name (encrypted)
  static const String licenseFileName = 'license.json.enc';

  /// Database file name (encrypted)
  static const String databaseFileName = 'content.db.enc';

  /// USB hidden folder name
  static const String usbFolderName = '.lms';

  /// Content folder name on USB
  static const String contentFolderName = 'content';
}
