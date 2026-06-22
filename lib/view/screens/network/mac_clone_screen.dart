import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/mac_clone_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';
import '../../common_widgets/info_tile.dart';

class MacCloneScreen extends StatefulWidget {
  const MacCloneScreen({super.key});

  @override
  State<MacCloneScreen> createState() => _MacCloneScreenState();
}

class _MacCloneScreenState extends State<MacCloneScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _macController;

  @override
  void initState() {
    super.initState();
    _macController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<MacCloneController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          ).then((_) {
        final config = context.read<MacCloneController>().config;
        if (config != null) {
          _macController.text = config.wanMac;
        }
      });
    }
  }

  @override
  void dispose() {
    _macController.dispose();
    super.dispose();
  }

  bool _isValidMac(String value) {
    final regex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
    return regex.hasMatch(value);
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final macCtrl = Provider.of<MacCloneController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final success = await macCtrl.saveConfig(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      _macController.text.trim(),
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('MAC Clone settings saved successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(macCtrl.error ?? 'Failed to save MAC Clone settings'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('MAC Clone'),
      ),
      body: Consumer<MacCloneController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading MAC details...'));
          }

          if (ctrl.state == AppState.error) {
            return Center(
              child: AppErrorWidget(
                message: ctrl.error ?? 'Error loading MAC details',
                onRetry: _loadData,
              ),
            );
          }

          final config = ctrl.config;
          if (config == null) {
            return const Center(child: Text('No MAC Clone details available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // MAC details (read only)
                  DashboardCardShell(
                    title: 'MAC Address References',
                    icon: Icons.info_outline_rounded,
                    iconColor: AppColors.info,
                    child: Column(
                      children: [
                        InfoTile(
                          label: 'PC\'s MAC Address',
                          value: config.pcMac.isNotEmpty ? config.pcMac : '0.0.0.0',
                          icon: Icons.computer_rounded,
                          isMonoValue: true,
                        ),
                        const DashboardCardDivider(),
                        InfoTile(
                          label: 'Factory MAC Address',
                          value: config.factoryMac.isNotEmpty ? config.factoryMac : '0.0.0.0',
                          icon: Icons.factory_rounded,
                          isMonoValue: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // MAC Cloning Configuration
                  DashboardCardShell(
                    title: 'MAC Clone Config',
                    icon: Icons.copy_rounded,
                    iconColor: AppColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('WAN MAC Address', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _macController,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'XX-XX-XX-XX-XX-XX',
                            hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'WAN MAC address is required';
                            }
                            if (!_isValidMac(val.trim())) {
                              return 'Format must be XX-XX-XX-XX-XX-XX (dashes)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Utility Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _macController.text = config.pcMac;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.border),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Text(
                                  'Clone PC MAC',
                                  style: AppTextStyle.bodySmall.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _macController.text = config.factoryMac;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.border),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Text(
                                  'Restore Factory',
                                  style: AppTextStyle.bodySmall.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Save Button
                  ElevatedButton(
                    onPressed: ctrl.isSaving ? null : _saveSettings,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: ctrl.isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Save Settings',
                            style: AppTextStyle.button.copyWith(color: Colors.white),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
