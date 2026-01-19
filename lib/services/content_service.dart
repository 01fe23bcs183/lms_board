import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/content.dart';
import 'encryption_service.dart';
import 'license_service.dart';
import 'usb_service.dart';

/// Service to load and decrypt content files from USB
class ContentService {
  static ContentService? _instance;
  static ContentService get instance => _instance ??= ContentService._();

  ContentService._();

  final UsbService _usbService = UsbService.instance;
  final EncryptionService _encryptionService = EncryptionService.instance;
  final LicenseService _licenseService = LicenseService.instance;

  String? _tempDir;
  final Map<String, String> _decryptedFileCache = {};

  /// Initialize content service
  Future<void> initialize() async {
    final dir = await getTemporaryDirectory();
    _tempDir = '${dir.path}/lms_content';

    // Create temp directory
    await Directory(_tempDir!).create(recursive: true);
    debugPrint('ContentService: Initialized with temp dir: $_tempDir');
  }

  /// Get decrypted content file path for viewing
  Future<String?> getContentFile(Content content) async {
    if (_tempDir == null) await initialize();

    // Check cache first
    final cacheKey = '${content.id}_${content.filePath}';
    if (_decryptedFileCache.containsKey(cacheKey)) {
      final cachedPath = _decryptedFileCache[cacheKey]!;
      if (await File(cachedPath).exists()) {
        return cachedPath;
      }
    }

    // Get content key
    final contentKey = _licenseService.contentKey;
    if (contentKey == null) {
      debugPrint('ContentService: No content key available');
      return null;
    }

    // For URL and YouTube, return the URL directly
    if (content.contentType == ContentType.url ||
        content.contentType == ContentType.youtube) {
      return content.url;
    }

    // Get file path on USB
    if (content.filePath == null) {
      debugPrint('ContentService: No file path for content ${content.id}');
      return null;
    }

    final encryptedPath = _usbService.getContentFilePath(content.filePath!);
    if (encryptedPath == null) {
      debugPrint('ContentService: USB not connected');
      return null;
    }

    // Check if encrypted file exists
    if (!await File(encryptedPath).exists()) {
      debugPrint('ContentService: File not found: $encryptedPath');
      return null;
    }

    // Decrypt to temp directory
    final decryptedPath = await _encryptionService.decryptFileToTemp(
      encryptedPath,
      contentKey,
      _tempDir!,
    );

    if (decryptedPath != null) {
      _decryptedFileCache[cacheKey] = decryptedPath;
    }

    return decryptedPath;
  }

  /// Get thumbnail file path
  Future<String?> getThumbnail(String? thumbnailPath) async {
    if (thumbnailPath == null) return null;
    if (_tempDir == null) await initialize();

    // Check cache
    final cacheKey = 'thumb_$thumbnailPath';
    if (_decryptedFileCache.containsKey(cacheKey)) {
      final cachedPath = _decryptedFileCache[cacheKey]!;
      if (await File(cachedPath).exists()) {
        return cachedPath;
      }
    }

    // Get content key
    final contentKey = _licenseService.contentKey;
    if (contentKey == null) return null;

    // Get file path on USB
    final encryptedPath = _usbService.getContentFilePath(thumbnailPath);
    if (encryptedPath == null) return null;

    // Check if file exists
    if (!await File(encryptedPath).exists()) return null;

    // Decrypt
    final decryptedPath = await _encryptionService.decryptFileToTemp(
      encryptedPath,
      contentKey,
      _tempDir!,
    );

    if (decryptedPath != null) {
      _decryptedFileCache[cacheKey] = decryptedPath;
    }

    return decryptedPath;
  }

  /// Clear all cached decrypted files
  Future<void> clearCache() async {
    try {
      if (_tempDir != null) {
        final dir = Directory(_tempDir!);
        if (await dir.exists()) {
          await dir.delete(recursive: true);
          await dir.create();
        }
      }
      _decryptedFileCache.clear();
      debugPrint('ContentService: Cache cleared');
    } catch (e) {
      debugPrint('ContentService: Error clearing cache: $e');
    }
  }

  /// Get content type icon
  String getContentIcon(ContentType type) {
    switch (type) {
      case ContentType.pdf:
        return '📄';
      case ContentType.video:
        return '🎬';
      case ContentType.youtube:
        return '▶️';
      case ContentType.url:
        return '🔗';
    }
  }

  /// Clean up on app close
  Future<void> dispose() async {
    await clearCache();
  }
}
