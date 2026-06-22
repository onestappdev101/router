import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/wireless_advanced_controller.dart';
import '../../../data/models/wireless_advanced_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';

class WirelessAdvancedScreen extends StatefulWidget {
  const WirelessAdvancedScreen({super.key});

  @override
  State<WirelessAdvancedScreen> createState() => _WirelessAdvancedScreenState();
}

class _WirelessAdvancedScreenState extends State<WirelessAdvancedScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _beaconController;
  late TextEditingController _rtsController;
  late TextEditingController _fragController;
  late TextEditingController _dtimController;
  bool _wmmEnabled = true;
  bool _shortGiEnabled = true;
  bool _apIsolationEnabled = false;

  @override
  void initState() {
    super.initState();
    _beaconController = TextEditingController();
    _rtsController = TextEditingController();
    _fragController = TextEditingController();
    _dtimController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<WirelessAdvancedController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          ).then((_) {
        final config = context.read<WirelessAdvancedController>().config;
        if (config != null) {
          _beaconController.text = config.beaconInterval.toString();
          _rtsController.text = config.rtsThreshold.toString();
          _fragController.text = config.fragmentationThreshold.toString();
          _dtimController.text = config.dtimInterval.toString();
          setState(() {
            _wmmEnabled = config.wmmEnabled;
            _shortGiEnabled = config.shortGiEnabled;
            _apIsolationEnabled = config.apIsolationEnabled;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _beaconController.dispose();
    _rtsController.dispose();
    _fragController.dispose();
    _dtimController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final advCtrl = Provider.of<WirelessAdvancedController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final newConfig = WirelessAdvancedModel(
      beaconInterval: int.tryParse(_beaconController.text) ?? 100,
      rtsThreshold: int.tryParse(_rtsController.text) ?? 2346,
      fragmentationThreshold: int.tryParse(_fragController.text) ?? 2346,
      dtimInterval: int.tryParse(_dtimController.text) ?? 1,
      wmmEnabled: _wmmEnabled,
      shortGiEnabled: _shortGiEnabled,
      apIsolationEnabled: _apIsolationEnabled,
    );

    final success = await advCtrl.saveConfig(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      newConfig,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wireless advanced settings saved successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(advCtrl.error ?? 'Failed to save advanced settings'),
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
        title: const Text('Advanced Wireless Settings'),
      ),
      body: Consumer<WirelessAdvancedController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading advanced settings...'));
          }

          if (ctrl.state == AppState.error) {
            return Center(
              child: AppErrorWidget(
                message: ctrl.error ?? 'Error loading settings',
                onRetry: _loadData,
              ),
            );
          }

          final config = ctrl.config;
          if (config == null) {
            return const Center(child: Text('No advanced config available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardCardShell(
                    title: 'Thresholds & Intervals',
                    icon: Icons.tune_rounded,
                    iconColor: AppColors.secondary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Beacon Interval
                        Text('Beacon Interval', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _beaconController,
                          keyboardType: TextInputType.number,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: '40 ~ 1000 (Default: 100)',
                            hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'Beacon Interval is required';
                            }
                            final num = int.tryParse(val);
                            if (num == null || num < 40 || num > 1000) {
                              return 'Must be between 40 and 1000';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // RTS Threshold
                        Text('RTS Threshold', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _rtsController,
                          keyboardType: TextInputType.number,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: '1 ~ 2346 (Default: 2346)',
                            hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'RTS Threshold is required';
                            }
                            final num = int.tryParse(val);
                            if (num == null || num < 1 || num > 2346) {
                              return 'Must be between 1 and 2346';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Fragmentation Threshold
                        Text('Fragmentation Threshold', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _fragController,
                          keyboardType: TextInputType.number,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: '256 ~ 2346 (Default: 2346)',
                            hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'Fragmentation Threshold is required';
                            }
                            final num = int.tryParse(val);
                            if (num == null || num < 256 || num > 2346) {
                              return 'Must be between 256 and 2346';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // DTIM Interval
                        Text('DTIM Interval', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _dtimController,
                          keyboardType: TextInputType.number,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: '1 ~ 255 (Default: 1)',
                            hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'DTIM Interval is required';
                            }
                            final num = int.tryParse(val);
                            if (num == null || num < 1 || num > 255) {
                              return 'Must be between 1 and 255';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Switches Card
                  DashboardCardShell(
                    title: 'Advanced Features',
                    icon: Icons.settings_rounded,
                    iconColor: AppColors.primary,
                    child: Column(
                      children: [
                        // WMM
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Enable WMM', style: AppTextStyle.label),
                                const SizedBox(height: 4),
                                Text(
                                  'Prioritize wireless data traffic',
                                  style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            Switch(
                              value: _wmmEnabled,
                              activeColor: AppColors.primary,
                              onChanged: (val) {
                                setState(() {
                                  _wmmEnabled = val;
                                });
                              },
                            ),
                          ],
                        ),
                        const Divider(color: AppColors.divider),

                        // Short GI
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Enable Short GI', style: AppTextStyle.label),
                                const SizedBox(height: 4),
                                Text(
                                  'Shorten guard interval for throughput',
                                  style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            Switch(
                              value: _shortGiEnabled,
                              activeColor: AppColors.primary,
                              onChanged: (val) {
                                setState(() {
                                  _shortGiEnabled = val;
                                });
                              },
                            ),
                          ],
                        ),
                        const Divider(color: AppColors.divider),

                        // AP Isolation
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Enable AP Isolation', style: AppTextStyle.label),
                                const SizedBox(height: 4),
                                Text(
                                  'Isolate wireless clients from each other',
                                  style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            Switch(
                              value: _apIsolationEnabled,
                              activeColor: AppColors.primary,
                              onChanged: (val) {
                                setState(() {
                                  _apIsolationEnabled = val;
                                });
                              },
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
