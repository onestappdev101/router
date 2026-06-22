import 'package:flutter/material.dart';
import 'main_dashboard_tab.dart';
import 'devices_tab.dart';
import 'settings_tab.dart';

class DashboardBody extends StatelessWidget {
  final int tabIndex;

  const DashboardBody({super.key, required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    switch (tabIndex) {
      case 0:
        return const MainDashboardTab();
      case 1:
        return const DevicesTab();
      case 2:
        return const SettingsTab();
      default:
        return const MainDashboardTab();
    }
  }
}
