import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/app_state.dart';
import '../../../provider/controllers/settings_controller.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../data/models/password_model.dart';
import '../../../data/models/backup_restore_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'System Tools',
          style: AppTextStyle.heading2.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: Consumer<SettingsController>(
        builder: (_, ctrl, _) {
          if (ctrl.successMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ctrl.successMessage!),
                  backgroundColor: Colors.green.shade700,
                ),
              );
              ctrl.clearMessages();
            });
          }
          if (ctrl.error != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ctrl.error!),
                  backgroundColor: Colors.red.shade700,
                ),
              );
              ctrl.clearMessages();
            });
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              _TimeSection(),
              SizedBox(height: 16),
              _DiagnosticsSection(),
              SizedBox(height: 16),
              _FirmwareSection(),
              SizedBox(height: 16),
              _FactoryResetSection(),
              SizedBox(height: 16),
              _BackupRestoreSection(),
              SizedBox(height: 16),
              _ChangePasswordSection(),
              SizedBox(height: 16),
              _SystemLogSection(),
              SizedBox(height: 16),
              _StatisticsSection(),
            ],
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceCard,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _TimeSection extends StatelessWidget {
  const _TimeSection();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'System Time',
      icon: Icons.access_time_rounded,
      children: [
        if (ctrl.state == AppState.loading)
          const Center(child: CircularProgressIndicator())
        else ...[
          if (ctrl.timeConfig != null) ...[
            _dataRow('Date',
                '${ctrl.timeConfig!.year}-${ctrl.timeConfig!.month.toString().padLeft(2, '0')}-${ctrl.timeConfig!.day.toString().padLeft(2, '0')}'),
            _dataRow('Time',
                '${ctrl.timeConfig!.hour.toString().padLeft(2, '0')}:${ctrl.timeConfig!.minute.toString().padLeft(2, '0')}:${ctrl.timeConfig!.second.toString().padLeft(2, '0')}'),
            _dataRow('Timezone', 'UTC${ctrl.timeConfig!.timezone >= 0 ? '+' : ''}${ctrl.timeConfig!.timezone}'),
          ],
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            _outlinedButton('Refresh', () {
              if (dash.repository != null && dash.session != null) {
                ctrl.fetchTime(dash.repository!, dash.session!);
              }
            }),
          ],
        ),
      ],
    );
  }
}

class _DiagnosticsSection extends StatefulWidget {
  const _DiagnosticsSection();

  @override
  State<_DiagnosticsSection> createState() => _DiagnosticsSectionState();
}

class _DiagnosticsSectionState extends State<_DiagnosticsSection> {
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'Diagnostics',
      icon: Icons.network_check_rounded,
      children: [
        TextField(
          controller: _addressController,
          decoration: const InputDecoration(
            hintText: 'IP address or domain name',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _outlinedButton('Ping', () {
              if (dash.repository != null && dash.session != null &&
                  _addressController.text.isNotEmpty) {
                ctrl.ping(dash.repository!, dash.session!, _addressController.text);
              }
            }),
            const SizedBox(width: 8),
            _outlinedButton('Traceroute', () {
              if (dash.repository != null && dash.session != null &&
                  _addressController.text.isNotEmpty) {
                ctrl.traceroute(dash.repository!, dash.session!, _addressController.text);
              }
            }),
          ],
        ),
        if (ctrl.pingResult != null && ctrl.pingResult!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SelectableText(ctrl.pingResult!, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ),
        ],
        if (ctrl.tracerouteResult != null && ctrl.tracerouteResult!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SelectableText(ctrl.tracerouteResult!, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ),
        ],
      ],
    );
  }
}

class _FirmwareSection extends StatelessWidget {
  const _FirmwareSection();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'Firmware Upgrade',
      icon: Icons.system_update_rounded,
      children: [
        _outlinedButton('Check for Updates', () {
          if (dash.repository != null && dash.session != null) {
            ctrl.fetchFirmwareInfo(dash.repository!, dash.session!);
          }
        }),
        if (ctrl.firmwareInfo != null && ctrl.firmwareInfo!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(ctrl.firmwareInfo!, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ),
        ],
      ],
    );
  }
}

class _FactoryResetSection extends StatelessWidget {
  const _FactoryResetSection();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'Factory Defaults',
      icon: Icons.restart_alt_rounded,
      children: [
        Text(
          'Restore the router to its factory default settings. All custom configurations will be lost.',
          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        _outlinedButton('Restore', () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Confirm Factory Reset'),
              content: const Text('All current settings will be lost. The router will reboot. Continue?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
              ],
            ),
          );
          if (confirm == true && dash.repository != null && dash.session != null) {
            ctrl.factoryReset(dash.repository!, dash.session!);
          }
        }),
      ],
    );
  }
}

class _BackupRestoreSection extends StatefulWidget {
  const _BackupRestoreSection();

  @override
  State<_BackupRestoreSection> createState() => _BackupRestoreSectionState();
}

class _BackupRestoreSectionState extends State<_BackupRestoreSection> {
  final _filenameController = TextEditingController();

  @override
  void dispose() {
    _filenameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'Backup & Restore',
      icon: Icons.backup_rounded,
      children: [
        _outlinedButton('Backup Configuration', () {
          if (dash.repository != null && dash.session != null) {
            ctrl.backupConfig(dash.repository!, dash.session!);
          }
        }),
        const SizedBox(height: 12),
        TextField(
          controller: _filenameController,
          decoration: const InputDecoration(
            hintText: 'Restore file path / name',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        _outlinedButton('Restore Configuration', () {
          if (dash.repository != null && dash.session != null &&
              _filenameController.text.isNotEmpty) {
            ctrl.restoreConfig(
              dash.repository!,
              dash.session!,
              BackupRestoreModel(filename: _filenameController.text),
            );
          }
        }),
      ],
    );
  }
}

class _ChangePasswordSection extends StatefulWidget {
  const _ChangePasswordSection();

  @override
  State<_ChangePasswordSection> createState() => _ChangePasswordSectionState();
}

class _ChangePasswordSectionState extends State<_ChangePasswordSection> {
  final _currentPwdCtrl = TextEditingController();
  final _newPwdCtrl = TextEditingController();
  final _confirmPwdCtrl = TextEditingController();

  @override
  void dispose() {
    _currentPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'Change Password',
      icon: Icons.lock_rounded,
      children: [
        TextField(
          controller: _currentPwdCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Current password',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _newPwdCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'New password',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _confirmPwdCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Confirm new password',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        _outlinedButton('Change Password', () {
          if (dash.repository != null && dash.session != null &&
              _newPwdCtrl.text == _confirmPwdCtrl.text &&
              _currentPwdCtrl.text.isNotEmpty &&
              _newPwdCtrl.text.isNotEmpty) {
            ctrl.changePassword(
              dash.repository!,
              dash.session!,
              PasswordModel(
                currentPassword: _currentPwdCtrl.text,
                newPassword: _newPwdCtrl.text,
                confirmPassword: _confirmPwdCtrl.text,
              ),
            );
          }
        }),
      ],
    );
  }
}

class _SystemLogSection extends StatelessWidget {
  const _SystemLogSection();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'System Log',
      icon: Icons.article_rounded,
      children: [
        _outlinedButton('View Logs', () {
          if (dash.repository != null && dash.session != null) {
            ctrl.fetchSystemLogs(dash.repository!, dash.session!);
          }
        }),
        if (ctrl.systemLogs != null && ctrl.systemLogs!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 200,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                ctrl.systemLogs!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatisticsSection extends StatelessWidget {
  const _StatisticsSection();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SettingsController>();
    final dash = context.watch<DashboardController>();

    return _SectionCard(
      title: 'Statistics',
      icon: Icons.bar_chart_rounded,
      children: [
        _outlinedButton('View Statistics', () {
          if (dash.repository != null && dash.session != null) {
            ctrl.fetchStatistics(dash.repository!, dash.session!);
          }
        }),
        if (ctrl.statistics != null && ctrl.statistics!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SelectableText(
              ctrl.statistics!,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }
}

Widget _dataRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ),
        Text(value, style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
      ],
    ),
  );
}

Widget _outlinedButton(String text, VoidCallback onPressed) {
  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: BorderSide(color: AppColors.primary),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    child: Text(text, style: const TextStyle(fontSize: 13)),
  );
}
