import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../../provider/controllers/home_controller.dart';
import '../../network/wan_config_screen.dart';
import '../../network/lan_config_screen.dart';
import '../../network/mac_clone_screen.dart';
import '../../wireless/wireless_settings_screen.dart';
import '../../wireless/wireless_security_screen.dart';
import '../../wireless/wireless_mac_filter_screen.dart';
import '../../wireless/wireless_advanced_screen.dart';
import '../../wireless/wireless_statistics_screen.dart';
import '../../dhcp/dhcp_settings_screen.dart';
import '../../dhcp/dhcp_client_list_screen.dart';
import '../../dhcp/dhcp_address_reservation_screen.dart';
import '../../forwarding/virtual_servers_screen.dart';
import '../../forwarding/port_triggering_screen.dart';
import '../../forwarding/dmz_screen.dart';
import '../../forwarding/upnp_screen.dart';
import '../../parental_control/parental_control_screen.dart';
import '../../access_control/access_control_screen.dart';
import '../../advanced_routing/advanced_routing_screen.dart';
import '../../bandwidth_control/bandwidth_control_screen.dart';
import '../../ip_mac_binding/ip_mac_binding_screen.dart';
import '../../ddns/ddns_screen.dart';
import '../../settings/settings_screen.dart';

class SidebarDrawer extends StatelessWidget {
  const SidebarDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardCtrl = Provider.of<DashboardController>(context);
    final homeCtrl = Provider.of<HomeController>(context);
    final router = dashboardCtrl.routerInfo;
    final session = dashboardCtrl.session;

    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppColors.primaryGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.router_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          router?.brand?.toUpperCase() ?? 'ROUTER',
                          style: AppTextStyle.overline.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          router?.model ?? 'Connected Device',
                          style: AppTextStyle.heading3.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.online,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              session?.baseUrl ?? '192.168.0.1',
                              style: AppTextStyle.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                children: [
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    isSelected: homeCtrl.currentTabIndex == 0,
                    onTap: () {
                      homeCtrl.setTabIndex(0);
                      Navigator.pop(context);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.devices_rounded,
                    title: 'Connected Devices',
                    isSelected: homeCtrl.currentTabIndex == 1,
                    onTap: () {
                      homeCtrl.setTabIndex(1);
                      Navigator.pop(context);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.settings_rounded,
                    title: 'Quick Settings',
                    isSelected: homeCtrl.currentTabIndex == 2,
                    onTap: () {
                      homeCtrl.setTabIndex(2);
                      Navigator.pop(context);
                    },
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    child: Divider(color: AppColors.divider),
                  ),

                  // Expandable Network Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.network_wifi_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'Network',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      initiallyExpanded: false,
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.public_rounded,
                          title: 'WAN Configuration',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const WanConfigScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.lan_rounded,
                          title: 'LAN Configuration',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const LanConfigScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.copy_rounded,
                          title: 'MAC Clone',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const MacCloneScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Expandable Wireless Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.wifi_tethering_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'Wireless',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      initiallyExpanded: false,
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.wifi_password_rounded,
                          title: 'Settings',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const WirelessSettingsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.security_rounded,
                          title: 'Security',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                  builder: (_) => const WirelessSecurityScreen()),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.filter_alt_rounded,
                          title: 'MAC Filtering',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                  builder: (_) => const WirelessMacFilterScreen()),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.tune_rounded,
                          title: 'Advanced Settings',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                  builder: (_) => const WirelessAdvancedScreen()),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.analytics_rounded,
                          title: 'Statistics',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                  builder: (_) => const WirelessStatisticsScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Expandable DHCP Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.lan_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'DHCP',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.settings_ethernet_rounded,
                          title: 'DHCP Settings',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const DhcpSettingsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.devices_rounded,
                          title: 'Client List',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const DhcpClientListScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.bookmark_added_rounded,
                          title: 'Address Reservation',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const DhcpAddressReservationScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Expandable Forwarding Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.swap_calls_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'Forwarding',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.router_rounded,
                          title: 'Virtual Servers',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const VirtualServersScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.notifications_active_rounded,
                          title: 'Port Triggering',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const PortTriggeringScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.security_rounded,
                          title: 'DMZ',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const DmzScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.sync_rounded,
                          title: 'UPnP',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const UpnpScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Expandable Advanced Routing Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.route_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'Advanced Routing',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.list_alt_rounded,
                          title: 'Routing List',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const AdvancedRoutingScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.table_chart_rounded,
                          title: 'System Routing Table',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const AdvancedRoutingScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Expandable Bandwidth Control Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.speed_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'Bandwidth Control',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.tune_rounded,
                          title: 'Control Settings',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const BandwidthControlScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.list_alt_rounded,
                          title: 'Rules List',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const BandwidthControlScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Expandable IP & MAC Binding Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.lan_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'IP & MAC Binding',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.list_alt_rounded,
                          title: 'ARP List',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const IpMacBindingScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.settings_rounded,
                          title: 'Binding Settings',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const IpMacBindingScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    child: Divider(color: AppColors.divider),
                  ),

                  // Expandable Access Control Section
                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(
                        Icons.security_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        'Access Control',
                        style: AppTextStyle.label.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      iconColor: AppColors.textSecondary,
                      collapsedIconColor: AppColors.textSecondary,
                      childrenPadding: const EdgeInsets.only(left: 16),
                      children: [
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.schedule_rounded,
                          title: 'Schedule',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const AccessControlScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.track_changes_rounded,
                          title: 'Target',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const AccessControlScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.computer_rounded,
                          title: 'Host',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const AccessControlScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDrawerSubItem(
                          context: context,
                          icon: Icons.rule_rounded,
                          title: 'Rule',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute<dynamic>(
                                builder: (_) => const AccessControlScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.family_restroom_rounded,
                    title: 'Parental Control',
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute<dynamic>(
                          builder: (_) => const ParentalControlScreen(),
                        ),
                      );
                    },
                  ),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.dns_rounded,
                    title: 'Dynamic DNS',
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute<dynamic>(
                          builder: (_) => const DdnsScreen(),
                        ),
                      );
                    },
                  ),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.build_rounded,
                    title: 'System Tools',
                    isSelected: false,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute<dynamic>(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Active Session Secured',
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surfaceCard : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: AppTextStyle.label.copyWith(
            color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDrawerSubItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppColors.textSecondary,
        size: 20,
      ),
      title: Text(
        title,
        style: AppTextStyle.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      dense: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onTap: onTap,
    );
  }
}
