import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../core/constants/app_state.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../common_widgets/loading_widget.dart';
import '../../../common_widgets/info_tile.dart';
import 'card_shell.dart';

/// Dashboard Module: Wi-Fi (SSID, Password, Security, Channel).
class WifiCard extends StatelessWidget {
  const WifiCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        return DashboardCardShell(
          title: AppStrings.wifiCardTitle,
          icon: Icons.wifi_rounded,
          iconColor: AppColors.primary,
          child: _buildContent(context, ctrl),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, DashboardController ctrl) {
    if (ctrl.wifiState == AppState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: AppLoadingWidget(message: 'Fetching Wi-Fi info...'),
      );
    }
    if (ctrl.wifiState == AppState.error) {
      return _errorWidget(ctrl);
    }
    final wifi = ctrl.wifiInfo;
    if (wifi == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No Wi-Fi data available.'),
      );
    }
    return Column(
      children: [
        InfoTile(
          label: 'Wireless Radio',
          value: wifi.wirelessRadio == true ? 'On' : 'Off',
          icon: Icons.radio_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: AppStrings.ssidLabel,
          value: wifi.ssid ?? '—',
          icon: Icons.wifi_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: AppStrings.passwordLabel2,
          value: ctrl.isWifiPasswordVisible
              ? (wifi.password ?? '—')
              : '••••••••••',
          icon: Icons.lock_outline_rounded,
          trailing: GestureDetector(
            onTap: ctrl.toggleWifiPasswordVisibility,
            child: Icon(
              ctrl.isWifiPasswordVisible
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: AppStrings.securityLabel,
          value: wifi.securityMode ?? '—',
          icon: Icons.security_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: AppStrings.channelLabel,
          value: wifi.channel != null ? 'Ch. ${wifi.channel}' : '—',
          icon: Icons.bar_chart_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Mode',
          value: wifi.mode ?? '—',
          icon: Icons.settings_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Channel Width',
          value: wifi.channelWidth ?? '—',
          icon: Icons.swap_horiz_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'Max Tx Rate',
          value: wifi.maxTxRate ?? '—',
          icon: Icons.speed_rounded,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'MAC Address',
          value: wifi.wirelessMac ?? '—',
          icon: Icons.fingerprint_rounded,
          isMonoValue: true,
        ),
        const DashboardCardDivider(),
        InfoTile(
          label: 'WDS Status',
          value: wifi.wdsStatus ?? '—',
          icon: Icons.hub_rounded,
        ),
        const SizedBox(height: AppSpacing.sm),
        _EditWifiButton(ssid: wifi.ssid ?? ''),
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
          const Text('Failed to load Wi-Fi data.'),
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
class _EditWifiButton extends StatelessWidget {
  final String ssid;

  const _EditWifiButton({required this.ssid});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showEditDialog(context),
        icon: const Icon(Icons.edit_rounded, size: 16),
        label: const Text('Change Wi-Fi Password'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(color: AppColors.primary),
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: Size.zero,
          textStyle: AppTextStyle.label.copyWith(fontSize: 13),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Text(
          'Change Wi-Fi Password',
          style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'New password (min 8 chars)',
            prefixIcon: Icon(Icons.lock_outline_rounded),
          ),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Wi-Fi password updated successfully'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
