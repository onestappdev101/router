import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/fallback_controller.dart';

class ManualEntryForm extends StatelessWidget {
  final Future<void> Function(String ip, String port, String username, String password) onConnect;

  const ManualEntryForm({super.key, required this.onConnect});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FallbackController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Manual Configuration',
          style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Enter your router details manually to establish a connection.',
          style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildField(
                label: 'IP Address',
                hint: '192.168.1.1',
                initialValue: controller.manualIp,
                onChanged: controller.setManualIp,
                keyboardType: TextInputType.url,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 1,
              child: _buildField(
                label: 'Port',
                hint: '80',
                initialValue: controller.manualPort,
                onChanged: controller.setManualPort,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _buildField(
          label: 'Username',
          hint: 'admin',
          initialValue: controller.manualUsername,
          onChanged: controller.setManualUsername,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildField(
          label: 'Password',
          hint: 'Enter router password',
          obscureText: true,
          initialValue: controller.manualPassword,
          onChanged: controller.setManualPassword,
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: controller.isManualEntryValid
                ? () => onConnect(
                      controller.manualIp.trim(),
                      controller.manualPort.trim(),
                      controller.manualUsername.trim(),
                      controller.manualPassword,
                    )
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: const Text('Establish Connection', style: AppTextStyle.button),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: controller.hideManualEntry,
            child: const Text('Back to Fallback Options'),
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required String initialValue,
    required ValueChanged<String> onChanged,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          initialValue: initialValue,
          onChanged: onChanged,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
