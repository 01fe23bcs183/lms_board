import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../models/license.dart';
import 'device_service.dart';
import 'encryption_service.dart';
import 'usb_service.dart';

/// Result of license validation
enum LicenseValidationResult {
  valid,
  noUsb,
  noLicenseFile,
  decryptionFailed,
  invalidFormat,
  boardNotAllowed,
  expired,
}

/// Service to validate and manage USB license
class LicenseService {
  static LicenseService? _instance;
  static LicenseService get instance => _instance ??= LicenseService._();

  LicenseService._();

  final DeviceService _deviceService = DeviceService.instance;
  final UsbService _usbService = UsbService.instance;
  final EncryptionService _encryptionService = EncryptionService.instance;

  License? _currentLicense;
  Uint8List? _contentKey;
  String? _currentBoardId;

  /// Get current validated license
  License? get currentLicense => _currentLicense;

  /// Get content decryption key (derived after license validation)
  Uint8List? get contentKey => _contentKey;

  /// Get current board ID
  String? get currentBoardId => _currentBoardId;

  /// Validate license on USB for current board
  Future<LicenseValidationResult> validateLicense() async {
    _currentLicense = null;
    _contentKey = null;

    // Step 1: Check USB connection
    final usbPath = await _usbService.detectUsb();
    if (usbPath == null) {
      debugPrint('LicenseService: No USB detected');
      return LicenseValidationResult.noUsb;
    }

    // Step 2: Check license file exists
    if (!await _usbService.hasLicenseFile()) {
      debugPrint('LicenseService: No license file on USB');
      return LicenseValidationResult.noLicenseFile;
    }

    // Step 3: Get board ID
    _currentBoardId = await _deviceService.getDeviceId();
    debugPrint('LicenseService: Board ID: $_currentBoardId');

    // Step 4: Derive key from board ID
    final key = _encryptionService.deriveKey(_currentBoardId!);

    // Step 5: Read and decrypt license file
    final licensePath = _usbService.licenseFilePath!;
    final encryptedData = await _usbService.readFile(licensePath);
    if (encryptedData == null) {
      debugPrint('LicenseService: Could not read license file');
      return LicenseValidationResult.noLicenseFile;
    }

    final decryptedJson = _encryptionService.decryptString(
      Uint8List.fromList(encryptedData),
      key,
    );
    if (decryptedJson == null) {
      debugPrint('LicenseService: Could not decrypt license');
      return LicenseValidationResult.decryptionFailed;
    }

    // Step 6: Parse license JSON
    try {
      final licenseMap = json.decode(decryptedJson) as Map<String, dynamic>;
      _currentLicense = License.fromMap(licenseMap);
      debugPrint(
        'LicenseService: License parsed: ${_currentLicense!.licenseId}',
      );
    } catch (e) {
      debugPrint('LicenseService: Invalid license format: $e');
      return LicenseValidationResult.invalidFormat;
    }

    // Step 7: Check if board is allowed
    if (!_currentLicense!.isBoardAllowed(_currentBoardId!)) {
      debugPrint('LicenseService: Board not in allowed list');
      return LicenseValidationResult.boardNotAllowed;
    }

    // Step 8: Check expiry
    if (_currentLicense!.isExpired) {
      debugPrint('LicenseService: License expired');
      return LicenseValidationResult.expired;
    }

    // Step 9: Derive content key
    if (_currentLicense!.contentKey != null) {
      // Use content key from license (base64 encoded)
      try {
        _contentKey = base64.decode(_currentLicense!.contentKey!);
      } catch (e) {
        // Fall back to board-derived key
        _contentKey = key;
      }
    } else {
      _contentKey = key;
    }

    debugPrint('LicenseService: License validated successfully');
    debugPrint(
      'LicenseService: Days remaining: ${_currentLicense!.daysRemaining}',
    );

    return LicenseValidationResult.valid;
  }

  /// Get human-readable error message for validation result
  String getErrorMessage(LicenseValidationResult result) {
    switch (result) {
      case LicenseValidationResult.valid:
        return 'License is valid';
      case LicenseValidationResult.noUsb:
        return 'No USB drive detected. Please insert the content USB.';
      case LicenseValidationResult.noLicenseFile:
        return 'Invalid USB drive. License file not found.';
      case LicenseValidationResult.decryptionFailed:
        return 'This USB is not authorized for this board.';
      case LicenseValidationResult.invalidFormat:
        return 'License file is corrupted. Please contact support.';
      case LicenseValidationResult.boardNotAllowed:
        return 'This USB is not authorized to work with this board.';
      case LicenseValidationResult.expired:
        return 'Your content license has expired. Please renew.';
    }
  }

  /// Clear license (on USB disconnect)
  void clearLicense() {
    _currentLicense = null;
    _contentKey = null;
  }
}
