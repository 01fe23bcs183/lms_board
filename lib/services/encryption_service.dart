import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/foundation.dart';
import '../constants/encryption_config.dart';

/// Service for AES-256 encryption/decryption
/// Used to decrypt license files and content from USB
class EncryptionService {
  static EncryptionService? _instance;
  static EncryptionService get instance => _instance ??= EncryptionService._();

  EncryptionService._();

  /// Derive encryption key from board ID and master salt
  /// This ensures each board has a unique key
  Uint8List deriveKey(String boardId) {
    final input = '$boardId${EncryptionConfig.masterSalt}';
    final hash = sha256.convert(utf8.encode(input));
    return Uint8List.fromList(hash.bytes);
  }

  /// Decrypt data using AES-256-CBC
  /// The encrypted data format: [16 bytes IV][encrypted data]
  Uint8List? decrypt(Uint8List encryptedData, Uint8List key) {
    try {
      if (encryptedData.length < EncryptionConfig.ivLength) {
        debugPrint('EncryptionService: Data too short for decryption');
        return null;
      }

      // Extract IV (first 16 bytes) and ciphertext
      final iv = enc.IV(encryptedData.sublist(0, EncryptionConfig.ivLength));
      final ciphertext = encryptedData.sublist(EncryptionConfig.ivLength);

      // Create encrypter
      final encrypter = enc.Encrypter(
        enc.AES(enc.Key(key), mode: enc.AESMode.cbc, padding: 'PKCS7'),
      );

      // Decrypt
      final encrypted = enc.Encrypted(ciphertext);
      final decrypted = encrypter.decryptBytes(encrypted, iv: iv);

      return Uint8List.fromList(decrypted);
    } catch (e) {
      debugPrint('EncryptionService: Decryption error: $e');
      return null;
    }
  }

  /// Decrypt a string (for JSON license files)
  String? decryptString(Uint8List encryptedData, Uint8List key) {
    final decrypted = decrypt(encryptedData, key);
    if (decrypted == null) return null;

    try {
      return utf8.decode(decrypted);
    } catch (e) {
      debugPrint('EncryptionService: UTF-8 decode error: $e');
      return null;
    }
  }

  /// Decrypt a file and return bytes
  Future<Uint8List?> decryptFile(String filePath, Uint8List key) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        debugPrint('EncryptionService: File not found: $filePath');
        return null;
      }

      final encryptedData = await file.readAsBytes();
      return decrypt(Uint8List.fromList(encryptedData), key);
    } catch (e) {
      debugPrint('EncryptionService: File decryption error: $e');
      return null;
    }
  }

  /// Decrypt a file to a temporary location for viewing
  /// Returns the path to the decrypted temp file
  Future<String?> decryptFileToTemp(
    String encryptedFilePath,
    Uint8List key,
    String tempDir,
  ) async {
    try {
      final decrypted = await decryptFile(encryptedFilePath, key);
      if (decrypted == null) return null;

      // Create temp file with original extension (remove .enc)
      String filename = encryptedFilePath.split('/').last;
      if (filename.endsWith(EncryptionConfig.encryptedExtension)) {
        filename = filename.substring(
          0,
          filename.length - EncryptionConfig.encryptedExtension.length,
        );
      }

      final tempFile = File('$tempDir/$filename');
      await tempFile.writeAsBytes(decrypted);

      return tempFile.path;
    } catch (e) {
      debugPrint('EncryptionService: Error creating temp file: $e');
      return null;
    }
  }

  // === ENCRYPTION METHODS (For Admin Utility App) ===
  // These are included here for reference/testing but will primarily
  // be used in the admin utility app

  /// Encrypt data using AES-256-CBC
  /// Returns: [16 bytes IV][encrypted data]
  Uint8List encryptData(Uint8List data, Uint8List key) {
    // Generate random IV
    final iv = enc.IV.fromSecureRandom(EncryptionConfig.ivLength);

    // Create encrypter
    final encrypter = enc.Encrypter(
      enc.AES(enc.Key(key), mode: enc.AESMode.cbc, padding: 'PKCS7'),
    );

    // Encrypt
    final encrypted = encrypter.encryptBytes(data, iv: iv);

    // Combine IV + ciphertext
    final result = Uint8List(iv.bytes.length + encrypted.bytes.length);
    result.setAll(0, iv.bytes);
    result.setAll(iv.bytes.length, encrypted.bytes);

    return result;
  }

  /// Encrypt a string
  Uint8List encryptString(String data, Uint8List key) {
    return encryptData(Uint8List.fromList(utf8.encode(data)), key);
  }

  /// Encrypt a file
  Future<bool> encryptFile(
    String inputPath,
    String outputPath,
    Uint8List key,
  ) async {
    try {
      final inputFile = File(inputPath);
      if (!await inputFile.exists()) return false;

      final data = await inputFile.readAsBytes();
      final encrypted = encryptData(Uint8List.fromList(data), key);

      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(encrypted);

      return true;
    } catch (e) {
      debugPrint('EncryptionService: File encryption error: $e');
      return false;
    }
  }
}
