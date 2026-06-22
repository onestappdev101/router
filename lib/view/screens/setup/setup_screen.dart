import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../provider/controllers/setup_controller.dart';
import 'widgets/setup_step_indicator.dart';
import 'widgets/setup_brand_content.dart';
import 'widgets/setup_firmware_content.dart';
import 'widgets/setup_discovery_content.dart';
import 'widgets/setup_fingerprint_content.dart';
import 'widgets/setup_driver_content.dart';
import 'widgets/setup_login_content.dart';
import '../../../core/constants/app_colors.dart';

class SetupScreen extends StatelessWidget {
  final VoidCallback? onCompleted;

  const SetupScreen({super.key, this.onCompleted});

  @override
  Widget build(BuildContext context) {
    return Consumer<SetupController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(context, controller),
          body: _buildBody(controller),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, SetupController controller) {
    return AppBar(
      title: const Text('Router Setup'),
      leading: controller.currentStep > 0
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: controller.previousStep,
            )
          : null,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: SetupStepIndicator(
          currentStep: controller.currentStep,
          totalSteps: controller.totalSteps,
          label: 'STEP ${controller.currentStep + 1} OF ${controller.totalSteps}',
        ),
      ),
    );
  }

  Widget _buildBody(SetupController controller) {
    final steps = <Widget>[
      const SetupBrandContent(),
      const SetupFirmwareContent(),
      const SetupDiscoveryContent(),
      const SetupFingerprintContent(),
      const SetupDriverContent(),
      SetupLoginContent(onCompleted: onCompleted),
    ];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: KeyedSubtree(
        key: ValueKey(controller.currentStep),
        child: steps[controller.currentStep],
      ),
    );
  }
}
