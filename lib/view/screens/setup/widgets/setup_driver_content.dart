import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/setup_controller.dart';
import '../../../common_widgets/status_badge.dart';

class SetupDriverContent extends StatelessWidget {
  const SetupDriverContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SetupController>();
    final driverName = controller.selectedDriverName ?? 'GenericDriver';
    final isLimited = driverName == 'GenericDriver';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xl),
          const Text(
            'Driver Selected',
            style: AppTextStyle.heading2,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'The app has matched the appropriate driver to communicate with your router.',
            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Card(
                    color: AppColors.surfaceCard,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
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
                                    child: Icon(Icons.memory_rounded, color: Colors.white, size: 16),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(
                                    'Active Plugin',
                                    style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
                                  ),
                                ],
                              ),
                              StatusBadge(
                                status: isLimited ? StatusType.limited : StatusType.online,
                                customLabel: isLimited ? 'LIMITED MODE' : 'SUPPORTED',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Driver Name',
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                              Text(
                                driverName,
                                style: AppTextStyle.mono.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isLimited) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.error),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'GenericDriver is active. Some advanced features might not be available.',
                              style: AppTextStyle.bodySmall.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: controller.goToLogin,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Continue to Login', style: AppTextStyle.button),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
