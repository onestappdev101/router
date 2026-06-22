import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/wireless_statistics_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';

class WirelessStatisticsScreen extends StatefulWidget {
  const WirelessStatisticsScreen({super.key});

  @override
  State<WirelessStatisticsScreen> createState() => _WirelessStatisticsScreenState();
}

class _WirelessStatisticsScreenState extends State<WirelessStatisticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<WirelessStatisticsController>().fetchStations(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Wireless Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Consumer<WirelessStatisticsController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading statistics...'));
          }

          if (ctrl.state == AppState.error) {
            return Center(
              child: AppErrorWidget(
                message: ctrl.error ?? 'Error loading statistics',
                onRetry: _loadData,
              ),
            );
          }

          if (ctrl.state == AppState.empty) {
            return const Center(
              child: Text(
                'No connected wireless stations found.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ctrl.stations.length,
            itemBuilder: (context, index) {
              final station = ctrl.stations[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: DashboardCardShell(
                  title: 'Station #${index + 1}',
                  icon: Icons.wifi_rounded,
                  iconColor: AppColors.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // MAC Address
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('MAC Address', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                          Text(
                            station.macAddress,
                            style: AppTextStyle.mono.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: AppColors.divider, height: 16),

                      // Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Security/Status', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              station.status,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: AppColors.divider, height: 16),

                      // Packets Sent
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Packets Sent', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                          Text(
                            station.packetsSent.toString(),
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: AppColors.divider, height: 16),

                      // Packets Received
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Packets Received', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                          Text(
                            station.packetsReceived.toString(),
                            style: const TextStyle(
                              color: AppColors.info,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
