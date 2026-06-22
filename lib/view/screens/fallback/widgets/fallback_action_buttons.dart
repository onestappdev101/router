import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';

class FallbackActionButtons extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onManualEntry;
  final VoidCallback onGenericMode;
  final VoidCallback onOpenBrowser;

  const FallbackActionButtons({
    super.key,
    required this.onRetry,
    required this.onManualEntry,
    required this.onGenericMode,
    required this.onOpenBrowser,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildActionButton(
          context,
          icon: Icons.refresh_rounded,
          title: 'Retry Detection',
          subtitle: 'Restart the network discovery and scanning pipeline',
          color: AppColors.primary,
          onTap: onRetry,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildActionButton(
          context,
          icon: Icons.edit_note_rounded,
          title: 'Manual Entry',
          subtitle: 'Manually configure the router IP and port settings',
          color: AppColors.info,
          onTap: onManualEntry,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildActionButton(
          context,
          icon: Icons.settings_power_rounded,
          title: 'Run Generic Mode',
          subtitle: 'Proceed in limited capability mode with fallback driver',
          color: AppColors.warning,
          onTap: onGenericMode,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildActionButton(
          context,
          icon: Icons.open_in_browser_rounded,
          title: 'Open in Browser',
          subtitle: 'Access the router config page via your default browser',
          color: AppColors.textSecondary,
          onTap: onOpenBrowser,
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppColors.surfaceCard,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyle.heading3.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textSecondary,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
