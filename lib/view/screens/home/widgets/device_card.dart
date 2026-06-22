import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../common_widgets/info_tile.dart';
import 'card_shell.dart';

class DeviceCard extends StatelessWidget {
  const DeviceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        final info = ctrl.routerInfo;
        return DashboardCardShell(
          title: 'Device',
          icon: Icons.router_rounded,
          iconColor: AppColors.primary,
          child: Column(
            children: [
              InfoTile(
                label: 'Brand / Model',
                value: info?.displayName ?? 'TP-Link Router',
                icon: Icons.info_outline_rounded,
              ),
              const DashboardCardDivider(),
              InfoTile(
                label: 'IP Address',
                value: info?.ip ?? '192.168.0.1',
                icon: Icons.settings_ethernet_rounded,
                isMonoValue: true,
              ),
              const DashboardCardDivider(),
              InfoTile(
                label: 'Firmware Version',
                value: ctrl.firmwareVersion ?? '—',
                icon: Icons.system_update_alt_rounded,
              ),
              const DashboardCardDivider(),
              InfoTile(
                label: 'Hardware Version',
                value: ctrl.wanInfo?.hardwareVersion ?? '—',
                icon: Icons.developer_board_rounded,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(child: _RebootButton(ctrl: ctrl)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _BackupButton()),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RebootButton extends StatelessWidget {
  final DashboardController ctrl;

  const _RebootButton({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: ctrl.isRebooting ? null : () => _confirmReboot(context),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.error.withValues(alpha: 0.12),
        foregroundColor: AppColors.error,
        side: const BorderSide(color: AppColors.error, width: 1),
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 10),
        minimumSize: Size.zero,
        textStyle: AppTextStyle.label.copyWith(fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: ctrl.isRebooting
          ? const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.error),
              ),
            )
          : const Icon(Icons.restart_alt_rounded, size: 16),
      label: Text(ctrl.isRebooting ? 'Rebooting...' : 'Reboot'),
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
    return OutlinedButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup feature coming soon'),
            backgroundColor: AppColors.surfaceCard,
          ),
        );
      },
      icon: const Icon(Icons.backup_rounded, size: 14),
      label: const Text('Backup Config'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: 10),
        minimumSize: Size.zero,
        textStyle: AppTextStyle.label.copyWith(fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
