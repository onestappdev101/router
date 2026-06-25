import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../../core/constants/app_state.dart';
import '../../../common_widgets/loading_widget.dart';
import '../../../common_widgets/info_tile.dart';
import 'card_shell.dart';

class TrafficStatsCard extends StatelessWidget {
  const TrafficStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        return DashboardCardShell(
          title: 'Traffic Statistics',
          icon: Icons.insights_rounded,
          iconColor: AppColors.success,
          child: _buildContent(ctrl),
        );
      },
    );
  }

  Widget _buildContent(DashboardController ctrl) {
    if (ctrl.wanState == AppState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: AppLoadingWidget(message: 'Loading traffic statistics...'),
      );
    }
    if (ctrl.wanState == AppState.error) {
      return _errorWidget(ctrl);
    }
    final wan = ctrl.wanInfo;
    if (wan == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No traffic data available.'),
      );
    }
    return Column(
      children: [
        InfoTile(
          label: 'Bytes Received',
          value: wan.bytesReceived ?? '—',
          icon: Icons.arrow_downward_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Bytes Sent',
          value: wan.bytesSent ?? '—',
          icon: Icons.arrow_upward_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Packets Received',
          value: wan.packetsReceived ?? '—',
          icon: Icons.download_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Packets Sent',
          value: wan.packetsSent ?? '—',
          icon: Icons.upload_rounded,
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
          const Text('Failed to load traffic data.'),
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
