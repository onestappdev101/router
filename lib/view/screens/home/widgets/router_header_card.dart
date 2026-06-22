import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../common_widgets/status_badge.dart';

class RouterHeaderCard extends StatelessWidget {
  const RouterHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardController>(
      builder: (context, ctrl, _) {
        final info = ctrl.routerInfo;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Row(
            children: [
              _RouterIcon(brand: info?.brand),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info?.displayName ?? 'RouterHub',
                      style: AppTextStyle.heading3.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info?.ip ?? '192.168.1.1',
                      style: AppTextStyle.mono.copyWith(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const StatusBadge(status: StatusType.online, compact: true),
                        if (info?.isLimitedMode == true) ...[
                          const SizedBox(width: 6),
                          const StatusBadge(status: StatusType.limited, compact: true),
                        ],
                        if (info?.driverName != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              info!.driverName!,
                              style: AppTextStyle.overline.copyWith(
                                color: Colors.white,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.signal_wifi_4_bar_rounded,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 28,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    info?.discoveryMethod == 'subnet_scan' ? 'Subnet' : 'Gateway',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RouterIcon extends StatelessWidget {
  final String? brand;

  const _RouterIcon({this.brand});

  IconData get _icon {
    switch (brand?.toLowerCase()) {
      case 'asus':
        return Icons.router_rounded;
      case 'openwrt':
        return Icons.terminal_rounded;
      default:
        return Icons.router_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(_icon, color: Colors.white, size: 30),
    );
  }
}
