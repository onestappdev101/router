import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../data/models/router_info_model.dart';
import '../../../../data/models/session_model.dart';
import '../../../../provider/controllers/dashboard_controller.dart';
import '../../../../provider/controllers/fallback_controller.dart';
import '../../../../provider/controllers/setup_controller.dart';
import 'widgets/fallback_action_buttons.dart';
import 'widgets/fallback_error_icon.dart';
import 'widgets/manual_entry_form.dart';

class FallbackScreen extends StatelessWidget {
  final VoidCallback? onResetSetup;

  const FallbackScreen({super.key, this.onResetSetup});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FallbackController>();
    final setupController = context.watch<SetupController>();
    final dashboardController = context.read<DashboardController>();

    final errorCode = controller.errorCode ?? 'UNKNOWN_ERROR';
    final phaseName = controller.phaseName ?? 'Router Setup';
    final errorMessage = controller.errorMessage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('System Error'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            controller.clearError();
            if (onResetSetup != null) {
              onResetSetup!();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.md),
              FallbackErrorIcon(errorCode: errorCode),
              const SizedBox(height: AppSpacing.lg),
              Text(
                phaseName,
                style: AppTextStyle.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorCode,
                style: AppTextStyle.heading2.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                errorMessage,
                style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              AnimatedCrossFade(
                firstChild: FallbackActionButtons(
                  onRetry: () {
                    controller.clearError();
                    setupController.retryDiscovery();
                    if (onResetSetup != null) {
                      onResetSetup!();
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  onManualEntry: controller.showManualEntry,
                  onGenericMode: () {
                    final genericSession = SessionModel(
                      routerIp: '192.168.1.1',
                      baseUrl: 'http://192.168.1.1',
                      username: 'admin',
                      token: 'generic_token',
                      sessionCookie: null,
                      authMethod: AppConstants.authBasic,
                      createdAt: DateTime.now(),
                      isLimitedMode: true,
                    );
                    final genericInfo = RouterInfoModel(
                      ip: '192.168.1.1',
                      brand: 'unknown',
                      model: 'Generic Router',
                      confidence: AppConstants.confidenceNone,
                      discoveryMethod: 'manual_fallback',
                      driverName: AppConstants.driverGeneric,
                      isLimitedMode: true,
                    );
                    dashboardController.setActiveSession(genericSession, genericInfo);
                    controller.clearError();
                    if (onResetSetup != null) {
                      onResetSetup!();
                    }
                  },
                  onOpenBrowser: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Opening http://192.168.1.1 in system browser...'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                ),
                secondChild: ManualEntryForm(
                  onConnect: (ip, port, username, password) async {
                    final manualSession = SessionModel(
                      routerIp: ip,
                      baseUrl: 'http://$ip:${port.isEmpty ? "80" : port}',
                      username: username,
                      token: 'manual_token_${DateTime.now().millisecondsSinceEpoch}',
                      sessionCookie: null,
                      authMethod: AppConstants.authBasic,
                      createdAt: DateTime.now(),
                      isLimitedMode: false,
                    );
                    final manualInfo = RouterInfoModel(
                      ip: ip,
                      brand: 'generic',
                      model: 'Manual Device',
                      confidence: AppConstants.confidenceHigh,
                      discoveryMethod: 'manual_override',
                      driverName: AppConstants.driverGeneric,
                      isLimitedMode: false,
                    );
                    dashboardController.setActiveSession(manualSession, manualInfo);
                    controller.clearError();
                    if (onResetSetup != null) {
                      onResetSetup!();
                    }
                  },
                ),
                crossFadeState: controller.isManualEntryMode
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
