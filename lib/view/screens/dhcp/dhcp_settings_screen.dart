import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/dhcp_settings_model.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/dhcp_settings_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class DhcpSettingsScreen extends StatefulWidget {
  const DhcpSettingsScreen({super.key});

  @override
  State<DhcpSettingsScreen> createState() => _DhcpSettingsScreenState();
}

class _DhcpSettingsScreenState extends State<DhcpSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _startIpCtrl;
  late TextEditingController _endIpCtrl;
  late TextEditingController _leaseCtrl;
  late TextEditingController _gatewayCtrl;
  late TextEditingController _domainCtrl;
  late TextEditingController _primaryDnsCtrl;
  late TextEditingController _secondaryDnsCtrl;
  bool _dhcpEnabled = true;
  bool _populated = false;

  @override
  void initState() {
    super.initState();
    _startIpCtrl = TextEditingController();
    _endIpCtrl = TextEditingController();
    _leaseCtrl = TextEditingController();
    _gatewayCtrl = TextEditingController();
    _domainCtrl = TextEditingController();
    _primaryDnsCtrl = TextEditingController();
    _secondaryDnsCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _startIpCtrl.dispose();
    _endIpCtrl.dispose();
    _leaseCtrl.dispose();
    _gatewayCtrl.dispose();
    _domainCtrl.dispose();
    _primaryDnsCtrl.dispose();
    _secondaryDnsCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<DhcpSettingsController>().fetchConfig(dash.repository!, dash.session!).then((_) {
        _populateFields();
      });
    }
  }

  void _populateFields() {
    if (!mounted || _populated) return;
    final config = context.read<DhcpSettingsController>().config;
    if (config == null) return;
    setState(() {
      _populated = true;
      _dhcpEnabled = config.dhcpServerEnabled;
      _startIpCtrl.text = config.startIp;
      _endIpCtrl.text = config.endIp;
      _leaseCtrl.text = config.leaseDuration.toString();
      _gatewayCtrl.text = config.gateway;
      _domainCtrl.text = config.domain;
      _primaryDnsCtrl.text = config.primaryDns;
      _secondaryDnsCtrl.text = config.secondaryDns;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    final config = DhcpSettingsModel(
      dhcpServerEnabled: _dhcpEnabled,
      startIp: _startIpCtrl.text.trim(),
      endIp: _endIpCtrl.text.trim(),
      leaseDuration: int.tryParse(_leaseCtrl.text.trim()) ?? 120,
      gateway: _gatewayCtrl.text.trim(),
      domain: _domainCtrl.text.trim(),
      primaryDns: _primaryDnsCtrl.text.trim(),
      secondaryDns: _secondaryDnsCtrl.text.trim(),
    );
    final ok = await context.read<DhcpSettingsController>().saveConfig(dash.repository!, dash.session!, config);
    if (!mounted) return;
    final ctrl = context.read<DhcpSettingsController>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? (ctrl.successMessage ?? 'Saved!') : (ctrl.error ?? 'Save failed')),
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('DHCP Settings', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          Consumer<DhcpSettingsController>(
            builder: (_, ctrl, __) => ctrl.isSaving
                ? const Padding(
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
      body: Consumer<DhcpSettingsController>(
        builder: (_, ctrl, __) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // DHCP Server toggle
                DashboardCardShell(
                  title: 'DHCP Server',
                  icon: Icons.dns_rounded,
                  iconColor: AppColors.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Automatically assigns IP addresses to devices on your network.',
                        style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Enable DHCP Server', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary)),
                          Switch(
                            value: _dhcpEnabled,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => setState(() => _dhcpEnabled = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // IP Address Pool
                DashboardCardShell(
                  title: 'IP Address Pool',
                  icon: Icons.format_list_numbered_rounded,
                  iconColor: AppColors.accent,
                  child: Column(
                    children: [
                      _field('Start IP Address', _startIpCtrl, '192.168.0.100', Icons.play_arrow_rounded, keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      _field('End IP Address', _endIpCtrl, '192.168.0.199', Icons.stop_rounded, keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      _field('Lease Time (minutes)', _leaseCtrl, '120', Icons.timer_rounded,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            if (n == null || n < 1) return 'Enter a valid duration';
                            return null;
                          }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Network Settings
                DashboardCardShell(
                  title: 'Network Settings',
                  icon: Icons.settings_ethernet_rounded,
                  iconColor: AppColors.online,
                  child: Column(
                    children: [
                      _field('Default Gateway', _gatewayCtrl, '192.168.0.1', Icons.router_rounded, keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      _field('Domain Name (optional)', _domainCtrl, 'local', Icons.domain_rounded, validator: (_) => null),
                      const SizedBox(height: 12),
                      _field('Primary DNS', _primaryDnsCtrl, '0.0.0.0', Icons.dns_rounded, keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      _field('Secondary DNS', _secondaryDnsCtrl, '0.0.0.0', Icons.dns_outlined, keyboardType: TextInputType.number),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('Save Settings', style: AppTextStyle.label.copyWith(color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, IconData icon,
      {TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace'),
          keyboardType: keyboardType,
          validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary.withValues(alpha: 0.5)),
            prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 18),
            filled: true,
            fillColor: AppColors.surfaceCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }
}
