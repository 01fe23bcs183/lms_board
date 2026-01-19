import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Provider for USB operations
class UsbProvider extends ChangeNotifier {
  final UsbWriterService _usbService = UsbWriterService.instance;
  final DatabaseService _dbService = DatabaseService.instance;

  List<String> _availableDrives = [];
  String? _selectedDrive;
  bool _isScanning = false;
  bool _isWriting = false;
  double _writeProgress = 0;
  String _writeStatus = '';
  String? _error;
  License? _usbLicense;

  // Getters
  List<String> get availableDrives => _availableDrives;
  String? get selectedDrive => _selectedDrive;
  bool get isScanning => _isScanning;
  bool get isWriting => _isWriting;
  double get writeProgress => _writeProgress;
  String get writeStatus => _writeStatus;
  String? get error => _error;
  License? get usbLicense => _usbLicense;
  bool get hasUsb => _availableDrives.isNotEmpty;

  /// Scan for USB drives
  Future<void> scanDrives() async {
    _isScanning = true;
    _error = null;
    notifyListeners();

    try {
      _availableDrives = await _usbService.detectUsbDrives();
      if (_availableDrives.isNotEmpty && _selectedDrive == null) {
        _selectedDrive = _availableDrives.first;
      }
    } catch (e) {
      _error = 'Failed to scan drives: $e';
    }

    _isScanning = false;
    notifyListeners();
  }

  /// Select a drive
  void selectDrive(String? drive) {
    _selectedDrive = drive;
    _usbLicense = null;
    notifyListeners();
  }

  /// Read license from selected USB
  Future<void> readLicenseFromUsb(String boardId) async {
    if (_selectedDrive == null) return;

    _usbLicense = await _usbService.readLicenseFromUsb(
      _selectedDrive!,
      boardId,
    );
    notifyListeners();
  }

  /// Write to USB
  Future<bool> writeToUsb({
    required License license,
    required String contentDbPath,
    String? contentFolderPath,
  }) async {
    if (_selectedDrive == null) {
      _error = 'No USB drive selected';
      notifyListeners();
      return false;
    }

    _isWriting = true;
    _writeProgress = 0;
    _writeStatus = 'Starting...';
    _error = null;
    notifyListeners();

    final result = await _usbService.writeToUsb(
      usbPath: _selectedDrive!,
      license: license,
      contentDbPath: contentDbPath,
      contentFolderPath: contentFolderPath,
      onProgress: (status, progress) {
        _writeStatus = status;
        _writeProgress = progress;
        notifyListeners();
      },
    );

    _isWriting = false;

    if (result.success) {
      // Record history
      await _dbService.insertUsbHistory(
        UsbHistory(
          customerId: license.customer.id,
          licenseId: license.licenseId,
          expiresOn: license.expiresOn,
          writtenAt: DateTime.now(),
        ),
      );
      notifyListeners();
      return true;
    } else {
      _error = result.error;
      notifyListeners();
      return false;
    }
  }

  /// Update license on USB
  Future<bool> updateLicenseOnUsb(License license, String boardId) async {
    if (_selectedDrive == null) {
      _error = 'No USB drive selected';
      notifyListeners();
      return false;
    }

    _isWriting = true;
    _error = null;
    notifyListeners();

    final result = await _usbService.updateLicense(
      usbPath: _selectedDrive!,
      license: license,
      boardId: boardId,
    );

    _isWriting = false;

    if (result.success) {
      _usbLicense = license;
      notifyListeners();
      return true;
    } else {
      _error = result.error;
      notifyListeners();
      return false;
    }
  }

  /// Format USB for LMS content
  Future<bool> formatUsb({bool clearAll = false}) async {
    if (_selectedDrive == null) {
      _error = 'No USB drive selected';
      notifyListeners();
      return false;
    }

    _isWriting = true;
    _writeStatus = 'Formatting USB...';
    _writeProgress = 0.5;
    _error = null;
    notifyListeners();

    final result = await _usbService.formatUsb(
      _selectedDrive!,
      clearAll: clearAll,
    );

    _isWriting = false;
    _writeProgress = 0;
    _writeStatus = '';

    if (result.success) {
      notifyListeners();
      return true;
    } else {
      _error = result.error;
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
