import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// USB status bar widget showing connection status and license expiry
class UsbStatusBar extends StatelessWidget {
  final bool isConnected;
  final int daysRemaining;
  final bool isExpiringSoon;
  final String? schoolName;

  const UsbStatusBar({
    super.key,
    required this.isConnected,
    required this.daysRemaining,
    this.isExpiringSoon = false,
    this.schoolName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.surfaceLight.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // USB status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isConnected
                  ? AppColors.success.withOpacity(0.2)
                  : AppColors.error.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isConnected ? Icons.usb : Icons.usb_off,
                  size: 16,
                  color: isConnected ? AppColors.success : AppColors.error,
                ),
                const SizedBox(width: 6),
                Text(
                  isConnected ? 'USB Connected' : 'USB Disconnected',
                  style: TextStyle(
                    color: isConnected ? AppColors.success : AppColors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // School name
          if (schoolName != null) ...[
            Expanded(
              child: Text(
                schoolName!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ] else
            const Spacer(),

          // License expiry
          if (isConnected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isExpiringSoon
                    ? AppColors.warning.withOpacity(0.2)
                    : AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isExpiringSoon ? Icons.warning_amber : Icons.verified,
                    size: 16,
                    color: isExpiringSoon
                        ? AppColors.warning
                        : AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$daysRemaining days remaining',
                    style: TextStyle(
                      color: isExpiringSoon
                          ? AppColors.warning
                          : AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
