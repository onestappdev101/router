import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/app_state.dart';
import '../../../data/models/ddns_config.dart';
import '../../../provider/controllers/ddns_controller.dart';
import '../../../provider/controllers/dashboard_controller.dart';

class DdnsScreen extends StatefulWidget {
  const DdnsScreen({super.key});

  @override
  State<DdnsScreen> createState() => _DdnsScreenState();
}

class _DdnsScreenState extends State<DdnsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    context.read<DdnsController>().fetchConfig(dash.repository!, dash.session!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'Dynamic DNS',
          style: AppTextStyle.heading2.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: Consumer<DdnsController>(
        builder: (_, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (ctrl.state == AppState.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${ctrl.error}', style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            );
          }
          return _DdnsForm(ctrl: ctrl);
        },
      ),
    );
  }
}

class _DdnsForm extends StatefulWidget {
  final DdnsController ctrl;

  const _DdnsForm({required this.ctrl});

  @override
  State<_DdnsForm> createState() => _DdnsFormState();
}

class _DdnsFormState extends State<_DdnsForm> {
  late TextEditingController _userCtrl;
  late TextEditingController _passCtrl;
  late int _provider;

  @override
  void initState() {
    super.initState();
    final cfg = widget.ctrl.config;
    _userCtrl = TextEditingController(text: cfg.username);
    _passCtrl = TextEditingController(text: cfg.password);
    _provider = cfg.provider;
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.ctrl;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ctrl.successMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              color: Colors.green.shade800,
              child: Text(ctrl.successMessage!, style: const TextStyle(color: Colors.white)),
            ),
          if (ctrl.error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              color: Colors.red.shade800,
              child: Text(ctrl.error!, style: const TextStyle(color: Colors.white)),
            ),
          Text('Service Provider', style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: _provider,
            dropdownColor: AppColors.surface,
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
            ),
            items: const [
              DropdownMenuItem(value: 0, child: Text('DynDNS')),
              DropdownMenuItem(value: 1, child: Text('NO-IP')),
              DropdownMenuItem(value: 2, child: Text('ORAY')),
              DropdownMenuItem(value: 3, child: Text('NO-IP (Alternative)')),
            ],
            onChanged: (v) => setState(() => _provider = v ?? 3),
          ),
          const SizedBox(height: 24),
          Text('Username', style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _userCtrl,
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 24),
          Text('Password', style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ctrl.config.active ? 'Status: Connected' : 'Status: Disconnected',
            style: AppTextStyle.bodyMedium.copyWith(
              color: ctrl.config.active ? Colors.green : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final config = DdnsConfig(
                  username: _userCtrl.text,
                  password: _passCtrl.text,
                  provider: _provider,
                );
                final dash = Provider.of<DashboardController>(context, listen: false);
                ctrl.saveConfig(dash.repository!, dash.session!, config);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Save'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                final config = DdnsConfig(
                  username: _userCtrl.text,
                  password: _passCtrl.text,
                  provider: _provider,
                );
                final dash = Provider.of<DashboardController>(context, listen: false);
                ctrl.login(dash.repository!, dash.session!, config);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Login'),
            ),
          ),
        ],
      ),
    );
  }
}
