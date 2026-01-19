import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/strings.dart';
import '../providers/customer_provider.dart';
import '../providers/usb_provider.dart';
import 'dashboard_screen.dart';
import 'customer_list_screen.dart';
import 'usb_prepare_screen.dart';

/// Main screen with sidebar navigation
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(AppStrings.dashboard, Icons.dashboard),
    _NavItem(AppStrings.customers, Icons.people),
    _NavItem(AppStrings.prepareUsb, Icons.usb),
  ];

  @override
  void initState() {
    super.initState();
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().loadCustomers();
      context.read<UsbProvider>().scanDrives();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),

          // Main content
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 220,
      color: AppColors.sidebar,
      child: Column(
        children: [
          // Logo area
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: AppColors.surfaceLight, height: 1),

          const SizedBox(height: 16),

          // Nav items
          ...List.generate(_navItems.length, (index) {
            final item = _navItems[index];
            final isSelected = _selectedIndex == index;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.sidebarActive
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListTile(
                leading: Icon(
                  item.icon,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  size: 20,
                ),
                title: Text(
                  item.label,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                onTap: () => setState(() => _selectedIndex = index),
                dense: true,
              ),
            );
          }),

          const Spacer(),

          // USB Status
          Consumer<UsbProvider>(
            builder: (context, usbProvider, _) {
              return Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: usbProvider.hasUsb
                      ? AppColors.success.withOpacity(0.2)
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      usbProvider.hasUsb ? Icons.usb : Icons.usb_off,
                      color: usbProvider.hasUsb
                          ? AppColors.success
                          : AppColors.textMuted,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      usbProvider.hasUsb
                          ? '${usbProvider.availableDrives.length} USB'
                          : 'No USB',
                      style: TextStyle(
                        color: usbProvider.hasUsb
                            ? AppColors.success
                            : AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        Icons.refresh,
                        size: 16,
                        color: usbProvider.isScanning
                            ? AppColors.textMuted
                            : AppColors.textSecondary,
                      ),
                      onPressed: usbProvider.isScanning
                          ? null
                          : () => usbProvider.scanDrives(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const CustomerListScreen();
      case 2:
        return const UsbPrepareScreen();
      default:
        return const DashboardScreen();
    }
  }
}

class _NavItem {
  final String label;
  final IconData icon;

  _NavItem(this.label, this.icon);
}
