import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/strings.dart';
import '../providers/app_provider.dart';
import '../services/device_service.dart';
import '../services/license_service.dart';
import 'splash_screen.dart';

/// Error screen - shows errors and retry options
class ErrorScreen extends StatefulWidget {
  const ErrorScreen({super.key});

  @override
  State<ErrorScreen> createState() => _ErrorScreenState();
}

class _ErrorScreenState extends State<ErrorScreen> {
  String? _deviceId;
  bool _loadingDeviceId = true;

  @override
  void initState() {
    super.initState();
    _loadDeviceId();
  }

  Future<void> _loadDeviceId() async {
    final id = await DeviceService.instance.getDeviceId();
    setState(() {
      _deviceId = id;
      _loadingDeviceId = false;
    });
  }

  void _copyDeviceId() {
    if (_deviceId != null) {
      Clipboard.setData(ClipboardData(text: _deviceId!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Device ID copied to clipboard!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  IconData _getErrorIcon(LicenseValidationResult? result) {
    switch (result) {
      case LicenseValidationResult.noUsb:
        return Icons.usb_off;
      case LicenseValidationResult.noLicenseFile:
      case LicenseValidationResult.invalidFormat:
        return Icons.error_outline;
      case LicenseValidationResult.decryptionFailed:
      case LicenseValidationResult.boardNotAllowed:
        return Icons.block;
      case LicenseValidationResult.expired:
        return Icons.timer_off;
      default:
        return Icons.error;
    }
  }

  String _getErrorTitle(LicenseValidationResult? result) {
    switch (result) {
      case LicenseValidationResult.noUsb:
        return AppStrings.errorNoUsb;
      case LicenseValidationResult.noLicenseFile:
        return AppStrings.errorInvalidUsb;
      case LicenseValidationResult.decryptionFailed:
      case LicenseValidationResult.boardNotAllowed:
        return AppStrings.errorUnauthorizedBoard;
      case LicenseValidationResult.expired:
        return AppStrings.errorExpired;
      case LicenseValidationResult.invalidFormat:
        return AppStrings.errorCorruptedData;
      default:
        return 'Error';
    }
  }

  Color _getErrorColor(LicenseValidationResult? result) {
    switch (result) {
      case LicenseValidationResult.noUsb:
        return AppColors.warning;
      case LicenseValidationResult.expired:
        return AppColors.error;
      default:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final result = provider.validationResult;
          final errorColor = _getErrorColor(result);

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Error icon
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: errorColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(
                      _getErrorIcon(result),
                      size: 48,
                      color: errorColor,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Error title
                  Text(
                    _getErrorTitle(result),
                    style: TextStyle(
                      color: errorColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Error message
                  Text(
                    provider.errorMessage ?? 'An unknown error occurred.',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // Device ID display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Board Device ID',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_loadingDeviceId)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SelectableText(
                                _deviceId ?? 'Unknown',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: const Icon(Icons.copy, size: 18),
                                color: AppColors.primary,
                                onPressed: _copyDeviceId,
                                tooltip: 'Copy to clipboard',
                              ),
                            ],
                          ),
                        const SizedBox(height: 4),
                        const Text(
                          'Use this ID in Admin Utility to authorize this board',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Retry button
                  if (result == LicenseValidationResult.noUsb ||
                      result == LicenseValidationResult.noLicenseFile)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const SplashScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text(
                        AppStrings.retry,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  // For permanent errors, show contact info
                  if (result == LicenseValidationResult.boardNotAllowed ||
                      result == LicenseValidationResult.expired ||
                      result == LicenseValidationResult.decryptionFailed) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            'Need Help?',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Contact your administrator or support team to resolve this issue.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
