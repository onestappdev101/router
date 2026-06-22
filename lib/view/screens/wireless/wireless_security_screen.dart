import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/wireless_security_controller.dart';
import '../../../data/models/wireless_security_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';

class WirelessSecurityScreen extends StatefulWidget {
  const WirelessSecurityScreen({super.key});

  @override
  State<WirelessSecurityScreen> createState() => _WirelessSecurityScreenState();
}

class _WirelessSecurityScreenState extends State<WirelessSecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _passwordController;
  late TextEditingController _intervalController;
  int _secTypeIndex = 3; // Default WPA/WPA2 Personal
  int _pskSecOpt = 3; // Default WPA2-PSK
  int _pskCipher = 1; // Default Auto (1)
  bool _isPasswordVisible = false;

  final Map<int, String> _secTypes = {
    0: 'Disable Security',
    3: 'WPA-PSK/WPA2-PSK (Personal)',
    1: 'WEP',
    2: 'WPA/WPA2 (Enterprise)',
  };

  final Map<int, String> _versions = {
    1: 'Automatic',
    2: 'WPA-PSK',
    3: 'WPA2-PSK',
  };

  final Map<int, String> _ciphers = {
    1: 'Automatic',
    2: 'TKIP',
    3: 'AES',
  };

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _intervalController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<WirelessSecurityController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          ).then((_) {
        final config = context.read<WirelessSecurityController>().config;
        if (config != null) {
          _passwordController.text = config.password;
          _intervalController.text = config.groupKeyUpdatePeriod.toString();
          setState(() {
            _secTypeIndex = _secTypes.containsKey(config.secTypeIndex) ? config.secTypeIndex : 3;
            _pskSecOpt = _versions.containsKey(config.pskSecOpt) ? config.pskSecOpt : 3;
            _pskCipher = _ciphers.containsKey(config.pskCipher) ? config.pskCipher : 1;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final secCtrl = Provider.of<WirelessSecurityController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final newConfig = WirelessSecurityModel(
      secTypeIndex: _secTypeIndex,
      pskSecOpt: _pskSecOpt,
      pskCipher: _pskCipher,
      password: _passwordController.text.trim(),
      groupKeyUpdatePeriod: int.tryParse(_intervalController.text) ?? 0,
    );

    final success = await secCtrl.saveConfig(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      newConfig,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wireless security saved successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(secCtrl.error ?? 'Failed to save security settings'),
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
        title: const Text('Wireless Security'),
      ),
      body: Consumer<WirelessSecurityController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading wireless security...'));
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
            return const Center(child: Text('No security config available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardCardShell(
                    title: 'Security Configuration',
                    icon: Icons.security_rounded,
                    iconColor: AppColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Security Type
                        Text('Security Type', style: AppTextStyle.label),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          dropdownColor: AppColors.surface,
                          value: _secTypeIndex,
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            fillColor: AppColors.surfaceElevated,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: _secTypes.entries.map((e) {
                            return DropdownMenuItem<int>(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _secTypeIndex = val;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Personal WPA Config details
                  if (_secTypeIndex == 3) ...[
                    DashboardCardShell(
                      title: 'WPA-PSK / WPA2-PSK Settings',
                      icon: Icons.lock_open_rounded,
                      iconColor: AppColors.secondary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Version
                          Text('Version', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            dropdownColor: AppColors.surface,
                            value: _pskSecOpt,
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            items: _versions.entries.map((e) {
                              return DropdownMenuItem<int>(
                                value: e.key,
                                child: Text(e.value),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _pskSecOpt = val;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),

                          // Encryption
                          Text('Encryption', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            dropdownColor: AppColors.surface,
                            value: _pskCipher,
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            items: _ciphers.entries.map((e) {
                              return DropdownMenuItem<int>(
                                value: e.key,
                                child: Text(e.value),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _pskCipher = val;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password
                          Text('Wireless Password', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Enter at least 8 characters',
                              hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: (val) {
                              if (_secTypeIndex == 3) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Password is required';
                                }
                                if (val.trim().length < 8) {
                                  return 'Password must be at least 8 characters';
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Group Key Update Interval
                          Text('Group Key Update Period (Seconds)', style: AppTextStyle.label),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _intervalController,
                            keyboardType: TextInputType.number,
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Enter 0 to disable automatic updates',
                              hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                              fillColor: AppColors.surfaceElevated,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            validator: (val) {
                              if (_secTypeIndex == 3) {
                                if (val == null || val.isEmpty) {
                                  return 'Update period is required';
                                }
                                final num = int.tryParse(val);
                                if (num == null || num < 0) {
                                  return 'Must be 0 or a positive number';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_secTypeIndex != 3 && _secTypeIndex != 0) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'Additional config fields for WEP / Enterprise can be edited on the router\'s admin webpage.',
                          style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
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
