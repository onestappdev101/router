import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_state.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../../provider/controllers/home_controller.dart';
import '../../../../data/models/connected_device_model.dart';
import '../../../common_widgets/loading_widget.dart';
import '../../../common_widgets/empty_state_widget.dart';
import '../../../common_widgets/status_badge.dart';
import 'card_shell.dart';

/// Dashboard Module: Connected Devices list.
class DevicesCard extends StatelessWidget {
  final bool fullPage;

  const DevicesCard({super.key, this.fullPage = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        if (fullPage) return _FullDevicesPage(ctrl: ctrl);
        return DashboardCardShell(
          title: AppStrings.devicesCardTitle,
          icon: Icons.devices_rounded,
          iconColor: AppColors.warning,
          child: _buildContent(ctrl, context),
        );
      },
    );
  }

  Widget _buildContent(DashboardController ctrl, BuildContext context) {
    if (ctrl.devicesState == AppState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: AppLoadingWidget(message: 'Scanning connected devices...'),
      );
    }
    if (ctrl.devicesState == AppState.empty || ctrl.connectedDevices.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No devices connected.',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    final devices = ctrl.connectedDevices;
    final preview = devices.take(3).toList();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${devices.length} ${AppStrings.deviceCount}',
              style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            Text(
              '${devices.where((d) => d.isOnline == true).length} online',
              style: AppTextStyle.bodySmall.copyWith(color: AppColors.online),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...preview.map((d) => _DeviceTile(device: d)),
        if (devices.length > 3)
          TextButton(
            onPressed: () {
              context.read<HomeController>().setTabIndex(1);
            },
            child: Text('View all ${devices.length} devices →'),
          ),
      ],
    );
  }
}

class _FullDevicesPage extends StatelessWidget {
  final DashboardController ctrl;

  const _FullDevicesPage({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    if (ctrl.devicesState == AppState.loading) {
      return const AppLoadingWidget(message: 'Scanning devices...');
    }
    if (ctrl.connectedDevices.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.devices_rounded,
        title: 'No devices connected',
        subtitle: 'Devices will appear here once they connect to the router.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: ctrl.connectedDevices.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _DeviceTile(device: ctrl.connectedDevices[i], expanded: true),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final ConnectedDeviceModel device;
  final bool expanded;

  const _DeviceTile({required this.device, this.expanded = false});

  IconData get _deviceIcon {
    final host = device.hostname?.toLowerCase() ?? '';
    if (host.contains('mac') || host.contains('macbook')) return Icons.laptop_mac_rounded;
    if (host.contains('iphone') || host.contains('android') || host.contains('samsung')) {
      return Icons.smartphone_rounded;
    }
    if (host.contains('tv') || host.contains('television')) return Icons.tv_rounded;
    if (host.contains('pi') || host.contains('raspberry')) return Icons.memory_rounded;
    if (host.contains('print')) return Icons.print_rounded;
    return Icons.devices_other_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = device.isOnline ?? false;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isOnline ? AppColors.primary : AppColors.textSecondary)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _deviceIcon,
              size: 20,
              color: isOnline ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.hostname ?? AppStrings.unknownDevice,
                  style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
                ),
                if (expanded) ...[
                  const SizedBox(height: 2),
                  Text(
                    device.macAddress ?? '—',
                    style: AppTextStyle.mono.copyWith(
                        color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  '${device.ipAddress ?? '—'} · ${device.connectionType ?? 'WiFi'}',
                  style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          StatusBadge(
            status: isOnline ? StatusType.online : StatusType.offline,
            compact: true,
          ),
        ],
      ),
    );
  }
}
