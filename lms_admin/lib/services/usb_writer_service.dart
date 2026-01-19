import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../constants/encryption_config.dart';
import '../models/models.dart';
import 'encryption_service.dart';

/// USB writer service - prepare encrypted USB drives
class UsbWriterService {
  static UsbWriterService? _instance;
  static UsbWriterService get instance => _instance ??= UsbWriterService._();

  UsbWriterService._();

  final EncryptionService _encryptionService = EncryptionService.instance;

  /// Detect connected USB drives (Windows)
  Future<List<String>> detectUsbDrives() async {
    final drives = <String>[];

    if (Platform.isWindows) {
      // Check removable drives D: through Z:
      for (var code = 68; code <= 90; code++) {
        final driveLetter = '${String.fromCharCode(code)}:';
        try {
          final dir = Directory(driveLetter);
          if (await dir.exists()) {
            // Check if it's a removable drive (basic check)
            drives.add(driveLetter);
          }
        } catch (e) {
          // Drive not accessible
        }
      }
    } else if (Platform.isAndroid || Platform.isLinux) {
      // Check common mount points
      final mountPoints = [
        '/storage',
        '/mnt/media_rw',
        '/mnt/usb',
        '/run/media',
      ];

      for (final mountPoint in mountPoints) {
        try {
          final dir = Directory(mountPoint);
          if (await dir.exists()) {
            await for (final entity in dir.list()) {
              if (entity is Directory) {
                drives.add(entity.path);
              }
            }
          }
        } catch (e) {
          // Mount point not accessible
        }
      }
    }

    return drives;
  }

  /// Format/prepare USB for LMS content (clears old LMS data)
  Future<WriteResult> formatUsb(String usbPath, {bool clearAll = false}) async {
    try {
      final usbDir = Directory(usbPath);
      if (!await usbDir.exists()) {
        return WriteResult.failure('USB drive not found');
      }

      // Delete existing LMS folders
      final lmsFolder = Directory('$usbPath/${EncryptionConfig.usbFolderName}');
      if (await lmsFolder.exists()) {
        await lmsFolder.delete(recursive: true);
      }

      final contentFolder = Directory(
        '$usbPath/${EncryptionConfig.contentFolderName}',
      );
      if (await contentFolder.exists()) {
        await contentFolder.delete(recursive: true);
      }

      // Delete README
      final readmeFile = File('$usbPath/README.txt');
      if (await readmeFile.exists()) {
        await readmeFile.delete();
      }

      // Optionally clear everything (except system hidden files)
      if (clearAll) {
        await for (final entity in usbDir.list()) {
          try {
            if (entity is Directory) {
              await entity.delete(recursive: true);
            } else if (entity is File) {
              await entity.delete();
            }
          } catch (e) {
            // Skip protected files
          }
        }
      }

      debugPrint('UsbWriterService: USB formatted at $usbPath');
      return WriteResult.success();
    } catch (e) {
      debugPrint('UsbWriterService: Format error: $e');
      return WriteResult.failure('Format failed: $e');
    }
  }

  /// Write license and content to USB
  Future<WriteResult> writeToUsb({
    required String usbPath,
    required License license,
    required String contentDbPath,
    String? contentFolderPath,
    void Function(String, double)? onProgress,
  }) async {
    try {
      // Use first board's ID to derive key (or generate a content key)
      if (license.allowedBoards.isEmpty) {
        return WriteResult.failure('No boards authorized');
      }

      final boardId = license.allowedBoards.first.boardId;
      final key = _encryptionService.deriveKey(boardId);

      onProgress?.call('Creating folder structure...', 0.1);

      // Create .lms folder
      final lmsFolder = Directory('$usbPath/${EncryptionConfig.usbFolderName}');
      await lmsFolder.create(recursive: true);

      // Create content folder
      final contentFolder = Directory(
        '$usbPath/${EncryptionConfig.contentFolderName}',
      );
      await contentFolder.create(recursive: true);
      await Directory('${contentFolder.path}/pdfs').create(recursive: true);
      await Directory('${contentFolder.path}/videos').create(recursive: true);
      await Directory(
        '${contentFolder.path}/thumbnails',
      ).create(recursive: true);

      onProgress?.call('Encrypting license...', 0.2);

      // Write encrypted license
      final licenseJson = json.encode(license.toJson());
      final encryptedLicense = _encryptionService.encryptString(
        licenseJson,
        key,
      );
      final licensePath =
          '${lmsFolder.path}/${EncryptionConfig.licenseFileName}';
      await File(licensePath).writeAsBytes(encryptedLicense);

      onProgress?.call('Encrypting database...', 0.4);

      // Encrypt and copy content database
      final dbDestPath =
          '${lmsFolder.path}/${EncryptionConfig.databaseFileName}';
      final dbEncrypted = await _encryptionService.encryptFile(
        contentDbPath,
        dbDestPath,
        key,
      );
      if (!dbEncrypted) {
        return WriteResult.failure('Failed to encrypt database');
      }

      onProgress?.call('Copying content files...', 0.6);

      // Copy and encrypt content files if provided
      if (contentFolderPath != null) {
        await _copyAndEncryptContent(
          contentFolderPath,
          contentFolder.path,
          key,
          onProgress,
        );
      }

      onProgress?.call('Writing README...', 0.9);

      // Write README file
      await File('$usbPath/README.txt').writeAsString('''
LMS Content Drive
=================

This USB drive contains encrypted educational content.

DO NOT modify or delete any files on this drive.

For support, contact your administrator.

License ID: ${license.licenseId}
Expires: ${license.expiresOn.toString().split(' ')[0]}
''');

      onProgress?.call('Complete!', 1.0);

      return WriteResult.success();
    } catch (e) {
      debugPrint('UsbWriterService: Write error: $e');
      return WriteResult.failure('Write failed: $e');
    }
  }

  Future<void> _copyAndEncryptContent(
    String sourcePath,
    String destPath,
    Uint8List key,
    void Function(String, double)? onProgress,
  ) async {
    final sourceDir = Directory(sourcePath);
    if (!await sourceDir.exists()) return;

    await for (final entity in sourceDir.list(recursive: true)) {
      if (entity is File) {
        final relativePath = entity.path.substring(sourcePath.length);
        final destFile =
            '$destPath$relativePath${EncryptionConfig.encryptedExtension}';

        await _encryptionService.encryptFile(entity.path, destFile, key);
      }
    }
  }

  /// Read license from USB
  Future<License?> readLicenseFromUsb(String usbPath, String boardId) async {
    try {
      final licensePath =
          '$usbPath/${EncryptionConfig.usbFolderName}/${EncryptionConfig.licenseFileName}';
      final file = File(licensePath);
      if (!await file.exists()) return null;

      final key = _encryptionService.deriveKey(boardId);
      final encryptedData = await file.readAsBytes();
      final jsonStr = _encryptionService.decryptString(
        Uint8List.fromList(encryptedData),
        key,
      );

      if (jsonStr == null) return null;

      final jsonMap = json.decode(jsonStr) as Map<String, dynamic>;
      return License.fromJson(jsonMap);
    } catch (e) {
      debugPrint('UsbWriterService: Read license error: $e');
      return null;
    }
  }

  /// Update license on USB (for renewal/board changes)
  Future<WriteResult> updateLicense({
    required String usbPath,
    required License license,
    required String boardId,
  }) async {
    try {
      final key = _encryptionService.deriveKey(boardId);

      final licenseJson = json.encode(license.toJson());
      final encryptedLicense = _encryptionService.encryptString(
        licenseJson,
        key,
      );
      final licensePath =
          '$usbPath/${EncryptionConfig.usbFolderName}/${EncryptionConfig.licenseFileName}';

      await File(licensePath).writeAsBytes(encryptedLicense);

      return WriteResult.success();
    } catch (e) {
      return WriteResult.failure('Update failed: $e');
    }
  }
}

/// Result of USB write operation
class WriteResult {
  final bool success;
  final String? error;

  WriteResult._(this.success, this.error);

  factory WriteResult.success() => WriteResult._(true, null);
  factory WriteResult.failure(String error) => WriteResult._(false, error);
}
