import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/wan_config_controller.dart';
import '../../../data/models/wan_config_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';
import '../../common_widgets/info_tile.dart';

class WanConfigScreen extends StatefulWidget {
  const WanConfigScreen({super.key});

  @override
  State<WanConfigScreen> createState() => _WanConfigScreenState();
}

class _WanConfigScreenState extends State<WanConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _mtuController;
  late TextEditingController _hostNameController;
  late TextEditingController _primaryDnsController;
  late TextEditingController _secondaryDnsController;
  bool _useStaticDns = false;

  @override
  void initState() {
    super.initState();
    _mtuController = TextEditingController();
    _hostNameController = TextEditingController();
    _primaryDnsController = TextEditingController();
    _secondaryDnsController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<WanConfigController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          ).then((_) {
        final config = context.read<WanConfigController>().config;
        if (config != null) {
          _mtuController.text = config.mtu.toString();
          _hostNameController.text = config.hostName;
          _primaryDnsController.text = config.primaryDns;
          _secondaryDnsController.text = config.secondaryDns;
          setState(() {
            _useStaticDns = config.useStaticDns;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _mtuController.dispose();
    _hostNameController.dispose();
    _primaryDnsController.dispose();
    _secondaryDnsController.dispose();
    super.dispose();
  }

  bool _isValidIp(String value) {
    final regex = RegExp(
        r'^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$');
    return regex.hasMatch(value);
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final wanCtrl = Provider.of<WanConfigController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final newConfig = WanConfigModel(
      ipAddress: wanCtrl.config?.ipAddress ?? '0.0.0.0',
      subnetMask: wanCtrl.config?.subnetMask ?? '0.0.0.0',
      gateway: wanCtrl.config?.gateway ?? '0.0.0.0',
      mtu: int.tryParse(_mtuController.text) ?? 1500,
      useStaticDns: _useStaticDns,
      primaryDns: _primaryDnsController.text,
      secondaryDns: _secondaryDnsController.text,
      hostName: _hostNameController.text,
    );

    final success = await wanCtrl.saveConfig(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      newConfig,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WAN settings saved successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(wanCtrl.error ?? 'Failed to save WAN settings'),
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
        title: const Text('WAN Configuration'),
      ),
      body: Consumer<WanConfigController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading WAN config...'));
          }

          if (ctrl.state == AppState.error) {
            return Center(
              child: AppErrorWidget(
                message: ctrl.error ?? 'Error loading WAN config',
                onRetry: _loadData,
              ),
            );
          }

          final config = ctrl.config;
          if (config == null) {
            return const Center(child: Text('No WAN config data available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // WAN Details Card (Read Only)
                  DashboardCardShell(
                    title: 'Internet / WAN Status',
                    icon: Icons.info_outline_rounded,
                    iconColor: AppColors.primary,
                    child: Column(
                      children: [
                        InfoTile(
                          label: 'IP Address',
                          value: config.ipAddress.isNotEmpty ? config.ipAddress : '0.0.0.0',
                          icon: Icons.dns_rounded,
                          isMonoValue: true,
                        ),
                        const DashboardCardDivider(),
                        InfoTile(
                          label: 'Subnet Mask',
                          value: config.subnetMask.isNotEmpty ? config.subnetMask : '0.0.0.0',
                          icon: Icons.grid_3x3_rounded,
                          isMonoValue: true,
                        ),
                        const DashboardCardDivider(),
                        InfoTile(
                          label: 'Default Gateway',
                          value: config.gateway.isNotEmpty ? config.gateway : '0.0.0.0',
                          icon: Icons.router_rounded,
                          isMonoValue: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // WAN Settings Card (Editable)
                  DashboardCardShell(
                    title: 'Parameters',
                    icon: Icons.tune_rounded,
                    iconColor: AppColors.secondary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Host Name
                        Text('Host Name', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _hostNameController,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Enter host name',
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
                              return 'Host name cannot be empty';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // MTU
                        Text('MTU Size (Bytes)', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _mtuController,
                          keyboardType: TextInputType.number,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: '576 ~ 1500 (Default: 1500)',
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
                              return 'MTU cannot be empty';
                            }
                            final num = int.tryParse(val);
                            if (num == null || num < 576 || num > 1500) {
                              return 'MTU must be between 576 and 1500';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // DNS settings Card (Editable)
                  DashboardCardShell(
                    title: 'DNS Servers Settings',
                    icon: Icons.settings_input_component_rounded,
                    iconColor: AppColors.accent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Use These DNS Servers', style: AppTextStyle.label),
                            Switch(
                              value: _useStaticDns,
                              activeColor: AppColors.primary,
                              onChanged: (val) {
                                setState(() {
                                  _useStaticDns = val;
                                });
                              },
                            ),
                          ],
                        ),
                        if (_useStaticDns) ...[
                          const SizedBox(height: 16),
                          Text('Primary DNS', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _primaryDnsController,
                            keyboardType: TextInputType.values[0], // IP text type
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Enter Primary DNS IP address',
                              hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            validator: (val) {
                              if (_useStaticDns) {
                                if (val == null || val.isEmpty) {
                                  return 'Primary DNS IP is required';
                                }
                                if (!_isValidIp(val)) {
                                  return 'Enter a valid IP address';
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Text('Secondary DNS (Optional)', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _secondaryDnsController,
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Enter Secondary DNS IP address',
                              hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            validator: (val) {
                              if (_useStaticDns && val != null && val.isNotEmpty) {
                                if (!_isValidIp(val)) {
                                  return 'Enter a valid IP address';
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
