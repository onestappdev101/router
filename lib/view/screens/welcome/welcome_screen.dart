import 'package:flutter/material.dart';
import 'widgets/welcome_content.dart';
import 'widgets/welcome_action_button.dart';
import '../../../core/constants/app_colors.dart';

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onGetStarted;

  const WelcomeScreen({super.key, required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const WelcomeContent(),
            const Spacer(),
            WelcomeActionButton(onGetStarted: onGetStarted),
          ],
        ),
      ),
    );
  }
}
