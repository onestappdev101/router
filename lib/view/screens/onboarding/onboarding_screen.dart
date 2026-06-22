import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../provider/controllers/onboarding_controller.dart';
import 'widgets/onboarding_page_content.dart';
import 'widgets/onboarding_dot_indicator.dart';
import 'widgets/onboarding_action_buttons.dart';

class OnboardingScreen extends StatelessWidget {
  final VoidCallback? onCompleted;

  const OnboardingScreen({super.key, this.onCompleted});

  @override
  Widget build(BuildContext context) {
    return Consumer<OnboardingController>(
      builder: (context, controller, child) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _SkipTopButton(onSkip: controller.skipToEnd),
                Expanded(child: _PageViewSection(controller: controller)),
                OnboardingDotIndicator(
                  itemCount: controller.pages.length,
                  currentIndex: controller.currentPage,
                ),
                OnboardingActionButtons(
                  isLastPage: controller.isLastPage,
                  onNext: () => _handleNext(context, controller),
                  onSkip: controller.skipToEnd,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleNext(BuildContext context, OnboardingController controller) {
    if (controller.isLastPage) {
      onCompleted?.call();
    } else {
      controller.nextPage();
    }
  }
}

class _SkipTopButton extends StatelessWidget {
  final VoidCallback onSkip;

  const _SkipTopButton({required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: onSkip,
          child: const Text('Skip'),
        ),
      ],
    );
  }
}

class _PageViewSection extends StatelessWidget {
  final OnboardingController controller;

  const _PageViewSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      itemCount: controller.pages.length,
      onPageChanged: controller.goToPage,
      itemBuilder: (context, index) {
        return OnboardingPageContent(
          page: controller.pages[index],
          isActive: index == controller.currentPage,
        );
      },
    );
  }
}
