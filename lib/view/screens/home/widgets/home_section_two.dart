import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_state.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../common_widgets/loading_widget.dart';
import '../../../common_widgets/info_tile.dart';
import '../../../common_widgets/status_badge.dart';
import 'card_shell.dart';

/// Dashboard Module: Internet (WAN Status, Public IP, Uptime).
class InternetCard extends StatelessWidget {
  const InternetCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        return DashboardCardShell(
          title: AppStrings.internetCardTitle,
          icon: Icons.language_rounded,
          iconColor: AppColors.secondary,
          child: _buildContent(ctrl),
        );
      },
    );
  }

  Widget _buildContent(DashboardController ctrl) {
    if (ctrl.wanState == AppState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: AppLoadingWidget(message: 'Checking internet status...'),
      );
    }
    if (ctrl.wanState == AppState.error) {
      return _errorWidget(ctrl);
    }
    final wan = ctrl.wanInfo;
    if (wan == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No internet data available.'),
      );
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('WAN Status',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            StatusBadge(
              status: wan.isConnected == true ? StatusType.online : StatusType.offline,
            ),
          ],
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'MAC Address',
          value: wan.wanMac ?? '—',
          icon: Icons.fingerprint_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'IP Address',
          value: wan.ipAddress ?? '—',
          icon: Icons.public_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Subnet Mask',
          value: wan.subnetMask ?? '—',
          icon: Icons.grid_3x3_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Default Gateway',
          value: wan.gateway ?? '—',
          icon: Icons.router_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'DNS Server',
          value: wan.dns1 != null
              ? (wan.dns2 != null ? '${wan.dns1}, ${wan.dns2}' : wan.dns1!)
              : '—',
          icon: Icons.dns_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Connection Type',
          value: wan.connectionType ?? '—',
          icon: Icons.cable_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: AppStrings.uptimeLabel,
          value: wan.uptime ?? '—',
          icon: Icons.timer_outlined,
        ),
        if (wan.downloadSpeed != null) ...[
          const DashboardCardDivider(),
          Row(
            children: [
              Expanded(
                child: _SpeedTile(
                  icon: Icons.arrow_downward_rounded,
                  color: AppColors.success,
                  label: 'Download',
                  value: wan.downloadSpeed ?? '—',
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _SpeedTile(
                  icon: Icons.arrow_upward_rounded,
                  color: AppColors.info,
                  label: 'Upload',
                  value: wan.uploadSpeed ?? '—',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _errorWidget(DashboardController ctrl) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.orange, size: 28),
          const SizedBox(height: 8),
          const Text('Failed to load internet data.'),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: ctrl.refreshAll,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
class _SpeedTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _SpeedTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600)),
              Text(value,
                  style: TextStyle(
                      fontSize: 12, color: color, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
