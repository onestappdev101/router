import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../provider/controllers/setup_controller.dart';

class SetupStageBottomBar extends StatelessWidget {
  const SetupStageBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SetupController>();
    return BottomNavigationBar(
      currentIndex: controller.currentStep,
      onTap: null,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      items: controller.stages
          .map((stage) => BottomNavigationBarItem(
                icon: Icon(stage.icon),
                label: stage.label,
              ))
          .toList(),
    );
  }
}
