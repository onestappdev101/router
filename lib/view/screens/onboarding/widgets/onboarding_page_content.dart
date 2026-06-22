import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../data/repositories/onboarding_repository.dart';

class OnboardingPageContent extends StatelessWidget {
  final OnboardingPage page;
  final bool isActive;

  const OnboardingPageContent({
    super.key,
    required this.page,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isActive ? 1.0 : 0.5,
      duration: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _IconPlaceholder(iconAsset: page.iconAsset),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              page.title,
              style: AppTextStyle.heading2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              page.description,
              style: AppTextStyle.bodyLarge.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconPlaceholder extends StatelessWidget {
  final String iconAsset;

  const _IconPlaceholder({required this.iconAsset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Icon(
        _iconData,
        size: 80,
        color: AppColors.primary,
      ),
    );
  }

  IconData get _iconData {
    switch (iconAsset) {
      case 'router':
        return Icons.router;
      case 'analytics':
        return Icons.analytics;
      case 'settings':
        return Icons.settings;
      default:
        return Icons.rocket_launch;
    }
  }
}
