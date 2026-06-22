import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../provider/controllers/home_controller.dart';
import 'widgets/dashboard_app_bar.dart';
import 'widgets/dashboard_body.dart';
import 'widgets/dashboard_bottom_nav.dart';
import 'widgets/sidebar_drawer.dart';

/// Phase 7 — Unified Router Dashboard.
/// Pure composition — no logic, state, or navigation here.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeController>(
      builder: (context, homeCtrl, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: DashboardAppBar(tabIndex: homeCtrl.currentTabIndex),
          drawer: const SidebarDrawer(),
          body: DashboardBody(tabIndex: homeCtrl.currentTabIndex),
          bottomNavigationBar: DashboardBottomNav(
            currentIndex: homeCtrl.currentTabIndex,
            onTap: homeCtrl.setTabIndex,
          ),
        );
      },
    );
  }
}
