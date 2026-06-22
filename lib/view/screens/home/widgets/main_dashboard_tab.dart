import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import 'router_header_card.dart';
import 'home_section_one.dart';
import 'home_section_two.dart';
import 'admin_card.dart';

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
          RouterHeaderCard(),
          SizedBox(height: 12),
          WifiCard(),
          SizedBox(height: 12),
          InternetCard(),
          SizedBox(height: 12),
          AdminCard(),
        ],
      ),
    );
  }
}
