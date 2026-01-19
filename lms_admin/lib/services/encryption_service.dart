import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/foundation.dart';
import '../constants/encryption_config.dart';

/// Encryption service - MUST MATCH LMS BOARD APP
class EncryptionService {
  static EncryptionService? _instance;
  static EncryptionService get instance => _instance ??= EncryptionService._();

  EncryptionService._();

  /// Derive encryption key from board ID and master salt
  Uint8List deriveKey(String boardId) {
    final input = '$boardId${EncryptionConfig.masterSalt}';
    final hash = sha256.convert(utf8.encode(input));
    return Uint8List.fromList(hash.bytes);
  }

  /// Encrypt data using AES-256-CBC
  /// Returns: [16 bytes IV][encrypted data]
  Uint8List encrypt(Uint8List data, Uint8List key) {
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
    return encrypt(Uint8List.fromList(utf8.encode(data)), key);
  }

  /// Decrypt data using AES-256-CBC
  Uint8List? decrypt(Uint8List encryptedData, Uint8List key) {
    try {
      if (encryptedData.length < EncryptionConfig.ivLength) {
        return null;
      }

      // Extract IV and ciphertext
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

  /// Decrypt to string
  String? decryptString(Uint8List encryptedData, Uint8List key) {
    final decrypted = decrypt(encryptedData, key);
    if (decrypted == null) return null;
    try {
      return utf8.decode(decrypted);
    } catch (e) {
      return null;
    }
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
      final encrypted = encrypt(Uint8List.fromList(data), key);

      final outputFile = File(outputPath);
      await outputFile.parent.create(recursive: true);
      await outputFile.writeAsBytes(encrypted);

      return true;
    } catch (e) {
      debugPrint('EncryptionService: Encrypt file error: $e');
      return false;
    }
  }

  /// Decrypt a file
  Future<Uint8List?> decryptFile(String filePath, Uint8List key) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;

      final encryptedData = await file.readAsBytes();
      return decrypt(Uint8List.fromList(encryptedData), key);
    } catch (e) {
      debugPrint('EncryptionService: Decrypt file error: $e');
      return null;
    }
  }
}
