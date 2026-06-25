import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../../core/constants/app_state.dart';
import '../../../common_widgets/loading_widget.dart';
import '../../../common_widgets/info_tile.dart';
import 'card_shell.dart';

class LanCard extends StatelessWidget {
  const LanCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        return DashboardCardShell(
          title: 'LAN Status',
          icon: Icons.settings_ethernet_rounded,
          iconColor: AppColors.info,
          child: _buildContent(ctrl),
        );
      },
    );
  }

  Widget _buildContent(DashboardController ctrl) {
    if (ctrl.wanState == AppState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: AppLoadingWidget(message: 'Loading LAN details...'),
      );
    }
    if (ctrl.wanState == AppState.error) {
      return _errorWidget(ctrl);
    }
    final wan = ctrl.wanInfo;
    if (wan == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No LAN data available.'),
      );
    }
    return Column(
      children: [
        InfoTile(
          label: 'MAC Address',
          value: wan.lanMac ?? '—',
          icon: Icons.fingerprint_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'IP Address',
          value: wan.lanIp ?? '—',
          icon: Icons.settings_phone_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Subnet Mask',
          value: wan.lanSubnetMask ?? '—',
          icon: Icons.grid_3x3_rounded,
          isMonoValue: true,
        ),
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
          const Text('Failed to load LAN data.'),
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
