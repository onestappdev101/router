import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/dmz_model.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/dmz_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class DmzScreen extends StatefulWidget {
  const DmzScreen({super.key});

  @override
  State<DmzScreen> createState() => _DmzScreenState();
}

class _DmzScreenState extends State<DmzScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ipCtrl;
  bool _dmzEnabled = false;
  bool _populated = false;

  @override
  void initState() {
    super.initState();
    _ipCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _ipCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<DmzController>().fetchConfig(dash.repository!, dash.session!).then((_) {
        _populateFields();
      });
    }
  }

  void _populateFields() {
    if (!mounted || _populated) return;
    final config = context.read<DmzController>().config;
    if (config == null) return;
    setState(() {
      _populated = true;
      _dmzEnabled = config.enabled;
      _ipCtrl.text = config.dmzIp;
    });
  }

  Future<void> _save() async {
    if (_dmzEnabled && !_formKey.currentState!.validate()) return;
    
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final config = DmzModel(
      enabled: _dmzEnabled,
      dmzIp: _dmzEnabled ? _ipCtrl.text.trim() : '0.0.0.0',
    );

    final ok = await context.read<DmzController>().saveConfig(dash.repository!, dash.session!, config);
    if (!mounted) return;
    final ctrl = context.read<DmzController>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? (ctrl.successMessage ?? 'DMZ settings saved') : (ctrl.error ?? 'Save failed')),
      backgroundColor: ok ? AppColors.online : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
    ctrl.clearMessages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('DMZ Host', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          Consumer<DmzController>(
            builder: (_, ctrl, _) => ctrl.isSaving
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                  )
                : TextButton(
                    onPressed: _save,
                    child: Text('Save', style: AppTextStyle.label.copyWith(color: AppColors.primary)),
                  ),
          ),
        ],
      ),
      body: Consumer<DmzController>(
        builder: (_, ctrl, _) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DashboardCardShell(
                  title: 'DMZ Host Configuration',
                  icon: Icons.security_rounded,
                  iconColor: AppColors.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expose a single local device to all external incoming ports. This is useful for gaming consoles or servers, but disables the firewall protections for that device.',
                        style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      Divider(height: 24, color: AppColors.border),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('DMZ Status', style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
                              const SizedBox(height: 2),
                              Text(
                                _dmzEnabled ? 'Exposing Host' : 'Firewall Active',
                                style: AppTextStyle.caption.copyWith(
                                  color: _dmzEnabled ? AppColors.error : AppColors.online,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Switch(
                            value: _dmzEnabled,
                            activeThumbColor: AppColors.primary,
                            onChanged: (val) {
                              setState(() {
                                _dmzEnabled = val;
                                if (!val) {
                                  _ipCtrl.text = '0.0.0.0';
                                } else if (_ipCtrl.text == '0.0.0.0' || _ipCtrl.text.isEmpty) {
                                  _ipCtrl.text = '192.168.0.100'; // Default guess
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_dmzEnabled)
                  DashboardCardShell(
                    title: 'Host Details',
                    icon: Icons.computer_rounded,
                    iconColor: AppColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _ipCtrl,
                          keyboardType: TextInputType.text,
                          decoration: const InputDecoration(
                            labelText: 'DMZ Host IP Address',
                            hintText: 'e.g. 192.168.0.100',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.lan_rounded),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Please enter DMZ host IP';
                            final regex = RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$');
                            if (!regex.hasMatch(val.trim())) return 'Invalid IP address format';
                            if (val.trim() == '0.0.0.0') return 'Cannot use 0.0.0.0 as active DMZ host';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: AppColors.error),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'WARNING: Exposing this IP leaves the device vulnerable to all external attacks.',
                                  style: AppTextStyle.caption.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
