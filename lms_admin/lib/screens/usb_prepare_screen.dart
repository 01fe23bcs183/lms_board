import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../constants/colors.dart';
import '../constants/strings.dart';
import '../models/models.dart';
import '../providers/customer_provider.dart';
import '../providers/usb_provider.dart';

/// USB prepare screen - write content to USB
class UsbPrepareScreen extends StatefulWidget {
  const UsbPrepareScreen({super.key});

  @override
  State<UsbPrepareScreen> createState() => _UsbPrepareScreenState();
}

class _UsbPrepareScreenState extends State<UsbPrepareScreen> {
  int _currentStep = 0;
  Customer? _selectedCustomer;
  String? _contentDbPath;
  List<BoardAuth> _selectedBoards = [];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            AppStrings.prepareUsb,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Prepare encrypted USB with content and license',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),

          const SizedBox(height: 32),

          // Stepper
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Steps sidebar
                SizedBox(
                  width: 200,
                  child: Column(
                    children: [
                      _StepIndicator(
                        step: 0,
                        currentStep: _currentStep,
                        title: 'Select Customer',
                        icon: Icons.person,
                      ),
                      _StepIndicator(
                        step: 1,
                        currentStep: _currentStep,
                        title: 'Authorize Boards',
                        icon: Icons.devices,
                      ),
                      _StepIndicator(
                        step: 2,
                        currentStep: _currentStep,
                        title: 'Select Content',
                        icon: Icons.folder,
                      ),
                      _StepIndicator(
                        step: 3,
                        currentStep: _currentStep,
                        title: 'Write to USB',
                        icon: Icons.usb,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 32),

                // Step content
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _buildStepContent(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildSelectCustomer();
      case 1:
        return _buildAuthorizeBoards();
      case 2:
        return _buildSelectContent();
      case 3:
        return _buildWriteToUsb();
      default:
        return const SizedBox();
    }
  }

  Widget _buildSelectCustomer() {
    return Consumer<CustomerProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Customer',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            if (provider.customers.isEmpty)
              const Text(
                'No customers available. Add a customer first.',
                style: TextStyle(color: AppColors.textMuted),
              )
            else
              ...provider.customers.map((customer) {
                final isSelected = _selectedCustomer?.id == customer.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surfaceLight,
                      ),
                    ),
                    tileColor: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : null,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      child: Text(
                        customer.name[0],
                        style: const TextStyle(color: AppColors.primary),
                      ),
                    ),
                    title: Text(
                      customer.name,
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      customer.schoolName ?? '',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedCustomer = customer;
                        _selectedBoards = [];
                      });
                      provider.selectCustomer(customer);
                    },
                  ),
                );
              }),

            const Spacer(),

            _buildNavigationButtons(canNext: _selectedCustomer != null),
          ],
        );
      },
    );
  }

  Widget _buildAuthorizeBoards() {
    return Consumer<CustomerProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Authorize Boards',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter Android Device IDs for boards that can access this USB',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),

            // Add board button
            ElevatedButton.icon(
              onPressed: () => _showAddBoardDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Board'),
            ),

            const SizedBox(height: 16),

            // Board list
            Expanded(
              child: provider.boardAuths.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.devices,
                            size: 48,
                            color: AppColors.textMuted.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No boards added yet',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Add board IDs to authorize smart boards',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      children: [
                        ...provider.boardAuths.map(
                          (auth) => _BoardAuthTile(
                            auth: auth,
                            isSelected: _selectedBoards.any(
                              (b) => b.boardId == auth.boardId,
                            ),
                            onToggle: () {
                              setState(() {
                                if (_selectedBoards.any(
                                  (b) => b.boardId == auth.boardId,
                                )) {
                                  _selectedBoards.removeWhere(
                                    (b) => b.boardId == auth.boardId,
                                  );
                                } else {
                                  _selectedBoards.add(auth);
                                }
                              });
                            },
                            onDelete: () =>
                                provider.removeBoardAuth(auth.boardId),
                          ),
                        ),
                      ],
                    ),
            ),

            _buildNavigationButtons(canNext: _selectedBoards.isNotEmpty),
          ],
        );
      },
    );
  }

  Widget _buildSelectContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Content Database',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        // Database file picker
        InkWell(
          onTap: _pickDatabaseFile,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _contentDbPath != null
                    ? AppColors.success
                    : AppColors.textMuted.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _contentDbPath != null
                      ? Icons.check_circle
                      : Icons.folder_open,
                  color: _contentDbPath != null
                      ? AppColors.success
                      : AppColors.textMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _contentDbPath ?? 'Click to select content database file',
                    style: TextStyle(
                      color: _contentDbPath != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
        const Text(
          'Note: The database should contain the content hierarchy (boards, mediums, classes, subjects, chapters, contents).',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),

        const Spacer(),

        _buildNavigationButtons(canNext: _contentDbPath != null),
      ],
    );
  }

  Widget _buildWriteToUsb() {
    return Consumer<UsbProvider>(
      builder: (context, usbProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Write to USB',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // USB selection
            if (usbProvider.availableDrives.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.textMuted.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.usb_off,
                      size: 48,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No USB drives detected',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Insert a USB drive and click Refresh',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: usbProvider.isScanning
                          ? null
                          : () => usbProvider.scanDrives(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      icon: Icon(
                        usbProvider.isScanning
                            ? Icons.hourglass_top
                            : Icons.refresh,
                        size: 18,
                      ),
                      label: Text(
                        usbProvider.isScanning ? 'Scanning...' : 'Refresh',
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.usb, color: AppColors.success, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Select USB Drive:',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => usbProvider.scanDrives(),
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: usbProvider.selectedDrive,
                      isExpanded: true,
                      underline: const SizedBox(),
                      dropdownColor: AppColors.surface,
                      style: const TextStyle(color: AppColors.textPrimary),
                      items: usbProvider.availableDrives
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                      onChanged: (v) => usbProvider.selectDrive(v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Format button
                  OutlinedButton.icon(
                    onPressed: usbProvider.isWriting
                        ? null
                        : () => _confirmFormat(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.warning,
                      side: BorderSide(
                        color: AppColors.warning.withOpacity(0.5),
                      ),
                    ),
                    icon: const Icon(Icons.cleaning_services, size: 16),
                    label: const Text('Format USB (Clear LMS Data)'),
                  ),
                ],
              ),

            const SizedBox(height: 24),

            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Summary:',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow('Customer', _selectedCustomer?.name ?? '-'),
                  _SummaryRow('Boards', '${_selectedBoards.length}'),
                  _SummaryRow(
                    'License Duration',
                    '${_selectedCustomer?.licenseMonths ?? 12} months',
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Progress
            if (usbProvider.isWriting)
              Column(
                children: [
                  LinearProgressIndicator(
                    value: usbProvider.writeProgress,
                    backgroundColor: AppColors.surfaceLight,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    usbProvider.writeStatus,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                ],
              ),

            // Error
            if (usbProvider.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        usbProvider.error!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      color: AppColors.error,
                      onPressed: () => usbProvider.clearError(),
                    ),
                  ],
                ),
              ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => setState(() => _currentStep--),
                  child: const Text('Back'),
                ),
                ElevatedButton.icon(
                  onPressed: usbProvider.isWriting || !usbProvider.hasUsb
                      ? null
                      : _writeToUsb,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  icon: const Icon(Icons.save, size: 18),
                  label: const Text('Write to USB'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavigationButtons({bool canNext = true}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (_currentStep > 0)
          TextButton(
            onPressed: () => setState(() => _currentStep--),
            child: const Text('Back'),
          ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: canNext ? () => setState(() => _currentStep++) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Next'),
        ),
      ],
    );
  }

  void _confirmFormat(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Format USB?',
          style: TextStyle(color: AppColors.warning),
        ),
        content: const Text(
          'This will delete all existing LMS data on the USB drive.\n\nThe USB will be cleared and ready for new content.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<UsbProvider>().formatUsb();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'USB formatted successfully!'
                          : 'Failed to format USB',
                    ),
                    backgroundColor: success
                        ? AppColors.success
                        : AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
            ),
            child: const Text('Format'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDatabaseFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      dialogTitle: 'Select Content Database',
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _contentDbPath = result.files.first.path;
      });
    }
  }

  void _showAddBoardDialog(BuildContext context) {
    final controller = TextEditingController();
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Add Board',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter the Device ID shown on the smart board\'s error screen',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Android Device ID *',
                hintText: 'e.g., abc123def456',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                hintStyle: const TextStyle(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Board Name (optional)',
                hintText: 'e.g., Room 101 Board',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                hintStyle: const TextStyle(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a Device ID'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }

              Navigator.pop(ctx);

              final success = await context
                  .read<CustomerProvider>()
                  .addBoardAuth(
                    BoardAuth(
                      boardId: controller.text.trim(),
                      boardName: nameController.text.trim().isEmpty
                          ? null
                          : nameController.text.trim(),
                    ),
                  );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Board added successfully!'
                          : 'Failed to add board',
                    ),
                    backgroundColor: success
                        ? AppColors.success
                        : AppColors.error,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _writeToUsb() async {
    if (_selectedCustomer == null || _contentDbPath == null) return;

    final license = License.create(
      customer: _selectedCustomer!,
      boards: _selectedBoards,
      durationMonths: _selectedCustomer!.licenseMonths,
    );

    final success = await context.read<UsbProvider>().writeToUsb(
      license: license,
      contentDbPath: _contentDbPath!,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('USB prepared successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class _StepIndicator extends StatelessWidget {
  final int step;
  final int currentStep;
  final String title;
  final IconData icon;

  const _StepIndicator({
    required this.step,
    required this.currentStep,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = step == currentStep;
    final isComplete = step < currentStep;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isComplete
                  ? AppColors.success
                  : isActive
                  ? AppColors.primary
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isComplete ? Icons.check : icon,
              size: 16,
              color: isComplete || isActive
                  ? Colors.white
                  : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardAuthTile extends StatelessWidget {
  final BoardAuth auth;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _BoardAuthTile({
    required this.auth,
    required this.isSelected,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (_) => onToggle(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        tileColor: AppColors.surfaceLight,
        title: Text(
          auth.boardName ?? 'Unnamed Board',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        subtitle: Text(
          auth.boardId,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
        secondary: IconButton(
          icon: const Icon(Icons.delete, size: 18),
          color: AppColors.error,
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
