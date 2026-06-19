import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';

class HomeSectionOne extends StatelessWidget {
  final int itemCount;

  const HomeSectionOne({super.key, required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF8B83FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Items',
                  style: AppTextStyle.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '$itemCount',
                  style: AppTextStyle.heading1,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'items in your queue',
                  style: AppTextStyle.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.inventory_2_outlined, size: 48, color: Colors.white),
        ],
      ),
    );
  }
}
