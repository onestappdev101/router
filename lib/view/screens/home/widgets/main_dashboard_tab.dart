import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import 'device_card.dart';
import 'lan_card.dart';
import 'home_section_one.dart'; // WifiCard (Wireless)
import 'home_section_two.dart'; // InternetCard (WAN)
import 'traffic_stats_card.dart'; // Traffic Statistics

class MainDashboardTab extends StatelessWidget {
  const MainDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<DashboardController>().refreshAll();
        await Future.delayed(const Duration(milliseconds: 1500));
      },
      color: AppColors.primary,
      backgroundColor: AppColors.surfaceCard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: const [
          DeviceCard(),
          SizedBox(height: 12),
          LanCard(),
          SizedBox(height: 12),
          WifiCard(), // Wireless
          SizedBox(height: 12),
          InternetCard(), // WAN
          SizedBox(height: 12),
          TrafficStatsCard(), // Traffic Statistics
        ],
      ),
    );
  }
}
