import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_state.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../common_widgets/loading_widget.dart';
import '../../../common_widgets/info_tile.dart';
import 'card_shell.dart';

/// Dashboard Module: Administration (firmware version, reboot, backup).
class AdminCard extends StatelessWidget {
  const AdminCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        return DashboardCardShell(
          title: AppStrings.adminCardTitle,
          icon: Icons.admin_panel_settings_rounded,
          iconColor: AppColors.error,
          child: _buildContent(context, ctrl),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, DashboardController ctrl) {
    if (ctrl.adminState == AppState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: AppLoadingWidget(message: 'Loading admin info...'),
      );
    }
    return Column(
      children: [
        InfoTile(
          label: AppStrings.firmwareLabel,
          value: ctrl.firmwareVersion ?? '—',
          icon: Icons.system_update_alt_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Hardware Version',
          value: ctrl.wanInfo?.hardwareVersion ?? '—',
          icon: Icons.developer_board_rounded,
        ),
        const DashboardCardDivider(),
        _RebootButton(ctrl: ctrl),
        const SizedBox(height: AppSpacing.sm),
        _BackupButton(),
      ],
    );
  }
}

class _RebootButton extends StatelessWidget {
  final DashboardController ctrl;

  const _RebootButton({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: ctrl.isRebooting ? null : () => _confirmReboot(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error.withValues(alpha: 0.15),
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error, width: 1),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          minimumSize: Size.zero,
          textStyle: AppTextStyle.label.copyWith(fontSize: 13),
        ),
        icon: ctrl.isRebooting
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.error),
                ),
              )
            : const Icon(Icons.restart_alt_rounded, size: 18),
        label: Text(ctrl.isRebooting ? 'Rebooting...' : AppStrings.rebootLabel),
      ),
    );
  }

  void _confirmReboot(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Text(
          AppStrings.rebootConfirm,
          style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
        ),
        content: Text(
          AppStrings.rebootConfirmMessage,
          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<DashboardController>().reboot();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text(AppStrings.rebootNow),
          ),
        ],
      ),
    );
  }
}

class _BackupButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Backup feature coming soon'),
              backgroundColor: AppColors.surfaceCard,
            ),
          );
        },
        icon: const Icon(Icons.backup_rounded, size: 16),
        label: const Text('Backup Config'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: Size.zero,
          textStyle: AppTextStyle.label.copyWith(fontSize: 13),
        ),
      ),
    );
  }
}
