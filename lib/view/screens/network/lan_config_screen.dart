import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/lan_config_controller.dart';
import '../../../data/models/lan_config_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';
import '../../common_widgets/info_tile.dart';

class LanConfigScreen extends StatefulWidget {
  const LanConfigScreen({super.key});

  @override
  State<LanConfigScreen> createState() => _LanConfigScreenState();
}

class _LanConfigScreenState extends State<LanConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ipController;
  late TextEditingController _customMaskController;
  int _subnetMaskIndex = 2; // Default 255.255.255.0

  final List<String> _subnetMaskOptions = [
    '255.0.0.0',
    '255.255.0.0',
    '255.255.255.0',
    'Other Mask'
  ];

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController();
    _customMaskController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<LanConfigController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          ).then((_) {
        final config = context.read<LanConfigController>().config;
        if (config != null) {
          _ipController.text = config.ipAddress;
          _customMaskController.text = config.customSubnetMask;
          setState(() {
            _subnetMaskIndex = config.subnetMaskIndex;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    _customMaskController.dispose();
    super.dispose();
  }

  bool _isValidIp(String value) {
    final regex = RegExp(
        r'^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$');
    return regex.hasMatch(value);
  }

  void _confirmAndSave() {
    if (!_formKey.currentState!.validate()) return;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              SizedBox(width: 10),
              Text('Reboot Required'),
            ],
          ),
          content: const Text(
            'Modification of IP address or Subnet Mask will result in the rebooting of the Router. Do you want to proceed?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('OK', style: TextStyle(color: AppColors.primary)),
              onPressed: () {
                Navigator.of(context).pop();
                _saveSettings();
              },
            ),
          ],
        );
      },
    );
  }

  void _saveSettings() async {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final lanCtrl = Provider.of<LanConfigController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final newConfig = LanConfigModel(
      macAddress: lanCtrl.config?.macAddress ?? '',
      ipAddress: _ipController.text,
      subnetMaskIndex: _subnetMaskIndex,
      customSubnetMask: _subnetMaskIndex == 3
          ? _customMaskController.text
          : _subnetMaskOptions[_subnetMaskIndex],
    );

    final success = await lanCtrl.saveConfig(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      newConfig,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('LAN settings saved. Router rebooting...'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lanCtrl.error ?? 'Failed to save LAN settings'),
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
        title: const Text('LAN Configuration'),
      ),
      body: Consumer<LanConfigController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading LAN config...'));
          }

          if (ctrl.state == AppState.error) {
            return Center(
              child: AppErrorWidget(
                message: ctrl.error ?? 'Error loading LAN config',
                onRetry: _loadData,
              ),
            );
          }

          final config = ctrl.config;
          if (config == null) {
            return const Center(child: Text('No LAN config data available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // LAN Status
                  DashboardCardShell(
                    title: 'LAN Status',
                    icon: Icons.settings_ethernet_rounded,
                    iconColor: AppColors.info,
                    child: Column(
                      children: [
                        InfoTile(
                          label: 'MAC Address',
                          value: config.macAddress.isNotEmpty ? config.macAddress : '0.0.0.0',
                          icon: Icons.fingerprint_rounded,
                          isMonoValue: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Parameter Editing
                  DashboardCardShell(
                    title: 'Parameters',
                    icon: Icons.edit_rounded,
                    iconColor: AppColors.secondary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // IP Address
                        Text('IP Address', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _ipController,
                          keyboardType: TextInputType.values[0],
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'e.g. 192.168.0.1',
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
                              return 'IP address cannot be empty';
                            }
                            if (!_isValidIp(val)) {
                              return 'Enter a valid IP address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Subnet Mask
                        Text('Subnet Mask', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _subnetMaskIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: List.generate(_subnetMaskOptions.length, (idx) {
                            return DropdownMenuItem<int>(
                              value: idx,
                              child: Text(_subnetMaskOptions[idx]),
                            );
                          }),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _subnetMaskIndex = val;
                              });
                            }
                          },
                        ),

                        // Custom Subnet Mask (Other Mask)
                        if (_subnetMaskIndex == 3) ...[
                          const SizedBox(height: 16),
                          Text('Other Subnet Mask', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _customMaskController,
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: 'e.g. 255.255.255.240',
                              hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            validator: (val) {
                              if (_subnetMaskIndex == 3) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Custom mask is required';
                                }
                                if (!_isValidIp(val)) {
                                  return 'Enter a valid Subnet Mask IP';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Save Button
                  ElevatedButton(
                    onPressed: ctrl.isSaving ? null : _confirmAndSave,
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
