import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_style.dart';

enum StatusType { online, offline, scanning, limited, error, unknown }

class StatusBadge extends StatelessWidget {
  final StatusType status;
  final String? customLabel;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.compact = false,
  });

  Color get _color {
    switch (status) {
      case StatusType.online:
        return AppColors.online;
      case StatusType.offline:
        return AppColors.offline;
      case StatusType.scanning:
        return AppColors.scanning;
      case StatusType.limited:
        return AppColors.limited;
      case StatusType.error:
        return AppColors.error;
      case StatusType.unknown:
        return AppColors.textSecondary;
    }
  }

  IconData get _icon {
    switch (status) {
      case StatusType.online:
        return Icons.check_circle_rounded;
      case StatusType.offline:
        return Icons.cancel_rounded;
      case StatusType.scanning:
        return Icons.radar;
      case StatusType.limited:
        return Icons.warning_amber_rounded;
      case StatusType.error:
        return Icons.error_rounded;
      case StatusType.unknown:
        return Icons.help_outline_rounded;
    }
  }

  String get _defaultLabel {
    switch (status) {
      case StatusType.online:
        return 'Online';
      case StatusType.offline:
        return 'Offline';
      case StatusType.scanning:
        return 'Scanning';
      case StatusType.limited:
        return 'Limited';
      case StatusType.error:
        return 'Error';
      case StatusType.unknown:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = customLabel ?? _defaultLabel;
    return Container(
      margin: EdgeInsets.only(bottom: 4),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: _color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: Colors.white, size: compact ? 10 : 12),
          const SizedBox(width: 4),
          Text(label,
            style: AppTextStyle.overline.copyWith(
              color: Colors.white,
              fontSize: compact ? 10 : 11,
            ),
          ),
        ],
      ),
    );
  }
}
