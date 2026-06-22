import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/wireless_settings_controller.dart';
import '../../../data/models/wireless_settings_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';

class WirelessSettingsScreen extends StatefulWidget {
  const WirelessSettingsScreen({super.key});

  @override
  State<WirelessSettingsScreen> createState() => _WirelessSettingsScreenState();
}

class _WirelessSettingsScreenState extends State<WirelessSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ssidController;
  int _regionIndex = 94; // Default United States (94)
  int _channelIndex = 15; // Default Auto (15)
  int _modeIndex = 5; // Default 11bgn mixed (5)
  int _chanWidthIndex = 2; // Default Auto (2)
  int _rateIndex = 71; // Default Max rate index
  bool _broadcastEnabled = true;

  final Map<int, String> _regions = {
    94: 'United States',
    93: 'United Kingdom',
    17: 'China',
    39: 'India',
    78: 'Singapore',
    4: 'Australia',
  };

  final Map<int, String> _channels = {
    15: 'Auto',
    1: 'Channel 1',
    2: 'Channel 2',
    3: 'Channel 3',
    4: 'Channel 4',
    5: 'Channel 5',
    6: 'Channel 6',
    7: 'Channel 7',
    8: 'Channel 8',
    9: 'Channel 9',
    10: 'Channel 10',
    11: 'Channel 11',
    12: 'Channel 12',
    13: 'Channel 13',
  };

  final Map<int, String> _modes = {
    1: '11b only',
    2: '11g only',
    3: '11n only',
    4: '11bg mixed',
    5: '11bgn mixed',
  };

  final Map<int, String> _widths = {
    2: 'Auto',
    1: '20MHz',
    3: '40MHz',
  };

  final Map<int, String> _rates = {
    71: '300Mbps (Max)',
    63: '150Mbps',
    41: '54Mbps',
    7: '11Mbps',
  };

  @override
  void initState() {
    super.initState();
    _ssidController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<WirelessSettingsController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          ).then((_) {
        final config = context.read<WirelessSettingsController>().config;
        if (config != null) {
          _ssidController.text = config.ssid;
          setState(() {
            _regionIndex = _regions.containsKey(config.regionIndex) ? config.regionIndex : 94;
            _channelIndex = _channels.containsKey(config.channelIndex) ? config.channelIndex : 15;
            _modeIndex = _modes.containsKey(config.modeIndex) ? config.modeIndex : 5;
            _chanWidthIndex = _widths.containsKey(config.chanWidthIndex) ? config.chanWidthIndex : 2;
            _rateIndex = _rates.containsKey(config.rateIndex) ? config.rateIndex : 71;
            _broadcastEnabled = config.broadcastEnabled;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _ssidController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final wlanCtrl = Provider.of<WirelessSettingsController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final newConfig = WirelessSettingsModel(
      ssid: _ssidController.text.trim(),
      regionIndex: _regionIndex,
      txPowerIndex: wlanCtrl.config?.txPowerIndex ?? 1,
      channelIndex: _channelIndex,
      modeIndex: _modeIndex,
      chanWidthIndex: _chanWidthIndex,
      rateIndex: _rateIndex,
      broadcastEnabled: _broadcastEnabled,
    );

    final success = await wlanCtrl.saveConfig(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      newConfig,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wireless settings saved successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(wlanCtrl.error ?? 'Failed to save wireless settings'),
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
        title: const Text('Wireless Settings'),
      ),
      body: Consumer<WirelessSettingsController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading wireless settings...'));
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
            return const Center(child: Text('No wireless config available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardCardShell(
                    title: 'Wireless parameters',
                    icon: Icons.wifi_tethering_rounded,
                    iconColor: AppColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // SSID
                        Text('Wireless Network Name (SSID)', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _ssidController,
                          maxLength: 32,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'e.g. MyWiFiNetwork',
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
                              return 'SSID is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Region
                        Text('Region', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _regionIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: _regions.entries.map((e) {
                            return DropdownMenuItem<int>(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _regionIndex = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Channel
                        Text('Channel', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _channelIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: _channels.entries.map((e) {
                            return DropdownMenuItem<int>(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _channelIndex = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Mode
                        Text('Mode', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _modeIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: _modes.entries.map((e) {
                            return DropdownMenuItem<int>(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _modeIndex = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Channel Width
                        Text('Channel Width', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _chanWidthIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: _widths.entries.map((e) {
                            return DropdownMenuItem<int>(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _chanWidthIndex = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Max Tx Rate
                        Text('Max TX Rate', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _rateIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: _rates.entries.map((e) {
                            return DropdownMenuItem<int>(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _rateIndex = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Enable SSID Broadcast
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Enable SSID Broadcast', style: AppTextStyle.label),
                            Switch(
                              value: _broadcastEnabled,
                              activeColor: AppColors.primary,
                              onChanged: (val) {
                                setState(() {
                                  _broadcastEnabled = val;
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
