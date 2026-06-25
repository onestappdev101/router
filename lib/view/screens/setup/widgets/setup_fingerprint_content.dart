import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../core/constants/app_state.dart';
import '../../../../provider/controllers/setup_controller.dart';
import '../../../common_widgets/status_badge.dart';

class SetupFingerprintContent extends StatelessWidget {
  const SetupFingerprintContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SetupController>();
    final isScanning = controller.fingerprintState == AppState.loading;
    final fp = controller.fingerprintResult;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xl),
          const Text(
            'Analyzing Router',
            style: AppTextStyle.heading2,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isScanning
                ? 'Probing router services to identify model and capabilities...'
                : 'Fingerprint completed successfully.',
            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isScanning
                    ? _buildScanningView()
                    : _buildResultView(fp),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildScanningView() {
    return Column(
      key: const ValueKey('scanning'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Querying HTTP Headers & APIs...',
          style: AppTextStyle.bodyLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Phase 3 — Fingerprinting',
          style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildResultView(dynamic fp) {
    if (fp == null) {
      return const Text('No fingerprint data found');
    }

    final String brand = fp.brand ?? 'Unknown';
    final String model = fp.model ?? 'Generic Device';
    final String firmware = fp.firmware ?? 'Stock';
    final String confidence = fp.confidence ?? 'none';

    StatusType statusType;
    if (confidence == 'high') {
      statusType = StatusType.online;
    } else if (confidence == 'medium') {
      statusType = StatusType.limited; // Or map appropriately
    } else {
      statusType = StatusType.error;
    }

    return Card(
      key: const ValueKey('result'),
      color: AppColors.surfaceCard,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.fingerprint_rounded, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      'Detected Signature',
                      style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
                    ),
                  ],
                ),
                StatusBadge(
                  status: statusType,
                  customLabel: confidence.toUpperCase(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            _buildDetailRow('Brand', brand.toUpperCase()),
            const SizedBox(height: AppSpacing.md),
            _buildDetailRow('Model / Series', model),
            const SizedBox(height: AppSpacing.md),
            _buildDetailRow('Firmware Type', firmware.toUpperCase()),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: AppTextStyle.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
