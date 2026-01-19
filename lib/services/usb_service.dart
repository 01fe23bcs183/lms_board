import 'dart:io';
import 'package:flutter/foundation.dart';
import '../constants/encryption_config.dart';

/// Service to detect and monitor USB storage devices
class UsbService {
  static UsbService? _instance;
  static UsbService get instance => _instance ??= UsbService._();

  UsbService._();

  String? _usbPath;

  /// Common USB mount paths on Android devices
  static const List<String> _commonUsbPaths = [
    '/storage',
    '/mnt/media_rw',
    '/mnt/usb',
    '/mnt/extSdCard',
  ];

  /// Get current USB mount path (null if not connected)
  String? get usbPath => _usbPath;

  /// Check if USB is currently connected
  bool get isConnected => _usbPath != null;

  /// Scan for connected USB storage
  Future<String?> detectUsb() async {
    _usbPath = null;

    try {
      for (final basePath in _commonUsbPaths) {
        final dir = Directory(basePath);
        if (!await dir.exists()) continue;

        // List subdirectories in the mount path
        await for (final entity in dir.list()) {
          if (entity is Directory) {
            final path = entity.path;

            // Skip internal storage paths
            if (path.contains('emulated') ||
                path.contains('self') ||
                path.contains('sdcard0')) {
              continue;
            }

            // Check if this looks like a USB drive by looking for our LMS folder
            final lmsFolder = Directory(
              '$path/${EncryptionConfig.lmsFolderName}',
            );
            if (await lmsFolder.exists()) {
              _usbPath = path;
              debugPrint('UsbService: Found LMS USB at: $_usbPath');
              return _usbPath;
            }

            // Also check root for license file
            final licenseFile = File(
              '$path/${EncryptionConfig.lmsFolderName}/${EncryptionConfig.licenseFileName}',
            );
            if (await licenseFile.exists()) {
              _usbPath = path;
              debugPrint(
                'UsbService: Found LMS USB (via license) at: $_usbPath',
              );
              return _usbPath;
            }
          }
        }
      }

      debugPrint('UsbService: No LMS USB found');
      return null;
    } catch (e) {
      debugPrint('UsbService: Error detecting USB: $e');
      return null;
    }
  }

  /// Get LMS folder path on USB
  String? get lmsFolderPath {
    if (_usbPath == null) return null;
    return '$_usbPath/${EncryptionConfig.lmsFolderName}';
  }

  /// Get content folder path on USB
  String? get contentFolderPath {
    if (_usbPath == null) return null;
    return '$_usbPath/${EncryptionConfig.contentFolderName}';
  }

  /// Get license file path
  String? get licenseFilePath {
    if (lmsFolderPath == null) return null;
    return '$lmsFolderPath/${EncryptionConfig.licenseFileName}';
  }

  /// Get database file path
  String? get databaseFilePath {
    if (lmsFolderPath == null) return null;
    return '$lmsFolderPath/${EncryptionConfig.databaseFileName}';
  }

  /// Get full path for a content file
  String? getContentFilePath(String relativePath) {
    if (contentFolderPath == null) return null;
    return '$contentFolderPath/$relativePath';
  }

  /// Check if license file exists on USB
  Future<bool> hasLicenseFile() async {
    final path = licenseFilePath;
    if (path == null) return false;
    return await File(path).exists();
  }

  /// Check if database file exists on USB
  Future<bool> hasDatabaseFile() async {
    final path = databaseFilePath;
    if (path == null) return false;
    return await File(path).exists();
  }

  /// Read raw bytes from a file on USB
  Future<List<int>?> readFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      debugPrint('UsbService: Error reading file $path: $e');
      return null;
    }
  }

  /// Clear USB path (simulate disconnect)
  void disconnect() {
    _usbPath = null;
  }

  /// For development: set a mock USB path
  void setMockPath(String path) {
    _usbPath = path;
  }
}
