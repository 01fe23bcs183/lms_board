/// Encryption configuration constants
///
/// IMPORTANT: The Admin Utility App must use the same values when encrypting content.
class EncryptionConfig {
  EncryptionConfig._();

  /// Master salt for key derivation (must match admin app)
  /// This is combined with board ID to create unique encryption keys
  static const String masterSalt = 'LMS_BOARD_2024_SECURE_SALT_KEY_v1';

  /// AES key length in bits
  static const int keyLength = 256;

  /// IV (Initialization Vector) length in bytes
  static const int ivLength = 16;

  /// File extension for encrypted files
  static const String encryptedExtension = '.enc';

  /// License file name
  static const String licenseFileName = 'license.json.enc';

  /// Database file name
  static const String databaseFileName = 'content.db.enc';

  /// LMS folder name on USB
  static const String lmsFolderName = '.lms';

  /// Content folder name on USB
  static const String contentFolderName = 'content';

  /// Subfolders in content
  static const String pdfFolder = 'pdfs';
  static const String videoFolder = 'videos';
  static const String thumbnailFolder = 'thumbnails';
}
