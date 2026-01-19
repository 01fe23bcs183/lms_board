import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Service to get unique device identifier for board-USB binding
class DeviceService {
  static DeviceService? _instance;
  static DeviceService get instance => _instance ??= DeviceService._();

  DeviceService._();

  String? _cachedDeviceId;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Get unique device ID (Android ID)
  /// This ID is used for board-USB binding validation
  Future<String> getDeviceId() async {
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await _deviceInfo.androidInfo;
        // Use Android ID - unique per device per app signing key
        _cachedDeviceId = androidInfo.id;
        debugPrint('DeviceService: Got Android ID: $_cachedDeviceId');
      } else {
        // For development/testing on other platforms
        _cachedDeviceId = 'dev-device-${DateTime.now().millisecondsSinceEpoch}';
        debugPrint('DeviceService: Using dev device ID: $_cachedDeviceId');
      }

      return _cachedDeviceId!;
    } catch (e) {
      debugPrint('DeviceService: Error getting device ID: $e');
      // Fallback device ID for testing
      _cachedDeviceId = 'fallback-device-id';
      return _cachedDeviceId!;
    }
  }

  /// Get device info for display purposes
  Future<Map<String, String>> getDeviceInfo() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final info = await _deviceInfo.androidInfo;
        return {
          'model': info.model,
          'manufacturer': info.manufacturer,
          'brand': info.brand,
          'device': info.device,
          'androidVersion': info.version.release,
          'sdkVersion': info.version.sdkInt.toString(),
        };
      }
      return {'platform': 'unknown'};
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// Clear cached device ID (for testing)
  void clearCache() {
    _cachedDeviceId = null;
  }
}
