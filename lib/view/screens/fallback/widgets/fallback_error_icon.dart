import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class FallbackErrorIcon extends StatelessWidget {
  final String errorCode;

  const FallbackErrorIcon({super.key, required this.errorCode});

  @override
  Widget build(BuildContext context) {
    final isConnectionError = errorCode.contains('TIMEOUT') || errorCode.contains('UNREACHABLE');
    final icon = isConnectionError ? Icons.wifi_off_rounded : Icons.error_outline_rounded;
    final color = isConnectionError ? AppColors.warning : AppColors.error;

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.25),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 20,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          size: 40,
          color: color,
        ),
      ),
    );
  }
}
