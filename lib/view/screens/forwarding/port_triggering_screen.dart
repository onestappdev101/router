import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/port_trigger_entry.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/port_triggering_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class PortTriggeringScreen extends StatefulWidget {
  const PortTriggeringScreen({super.key});

  @override
  State<PortTriggeringScreen> createState() => _PortTriggeringScreenState();
}

class _PortTriggeringScreenState extends State<PortTriggeringScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<PortTriggeringController>().fetchRules(dash.repository!, dash.session!);
    }
  }

  Future<void> _delete(int index) async {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Rule', style: AppTextStyle.heading3),
        content: const Text('Are you sure you want to delete this port triggering rule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final ok = await context.read<PortTriggeringController>().deleteRule(dash.repository!, dash.session!, index);
      if (!mounted) return;
      final ctrl = context.read<PortTriggeringController>();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? (ctrl.successMessage ?? 'Rule deleted') : (ctrl.error ?? 'Delete failed')),
        backgroundColor: ok ? AppColors.online : AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      ctrl.clearMessages();
    }
  }

  Future<void> _deleteAll() async {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete All', style: AppTextStyle.heading3),
        content: const Text('Are you sure you want to delete ALL port triggering rules?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final ok = await context.read<PortTriggeringController>().deleteAllRules(dash.repository!, dash.session!);
      if (!mounted) return;
      final ctrl = context.read<PortTriggeringController>();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? (ctrl.successMessage ?? 'All rules deleted') : (ctrl.error ?? 'Action failed')),
        backgroundColor: ok ? AppColors.online : AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      ctrl.clearMessages();
    }
  }

  void _showRuleDialog({PortTriggerEntry? entry, int? index}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PortTriggerFormDialog(
        entry: entry,
        index: index,
        onSave: () => _load(),
      ),
    );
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
        title: Text('Port Triggering', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: _load,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: Icon(Icons.delete_sweep_rounded, color: AppColors.error),
            onPressed: _deleteAll,
            tooltip: 'Delete All',
          ),
        ],
      ),
      body: Consumer<PortTriggeringController>(
        builder: (_, ctrl, __) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();
          if (ctrl.error != null && ctrl.rules.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                  const SizedBox(height: 16),
                  Text('Failed to load rules', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DashboardCardShell(
                title: 'Port Triggering Rules',
                icon: Icons.notifications_active_rounded,
                iconColor: AppColors.primary,
                child: Text(
                  'Dynamically open incoming ports when local devices send traffic on trigger ports.',
                  style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              if (ctrl.rules.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(Icons.flash_on_outlined, size: 48, color: AppColors.textSecondary),
                        const SizedBox(height: 16),
                        Text('No port triggering rules configured', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                )
              else
                ...ctrl.rules.asMap().entries.map((e) => _buildRuleCard(e.value, e.key)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRuleDialog(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildRuleCard(PortTriggerEntry entry, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.electric_bolt_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trigger Port: ${entry.triggerPort}',
                      style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Incoming Port(s): ${entry.incomingPorts}',
                      style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (entry.enabled ? AppColors.online : AppColors.textSecondary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  entry.enabled ? 'Enabled' : 'Disabled',
                  style: AppTextStyle.caption.copyWith(
                    color: entry.enabled ? AppColors.online : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 24, color: AppColors.border),
          Row(
            children: [
              Text(
                'Trigger Proto: ${entry.protocolLabel(entry.triggerProtocol)}  |  Inbound Proto: ${entry.protocolLabel(entry.incomingProtocol)}',
                style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.edit_rounded, color: AppColors.primary, size: 20),
                onPressed: () => _showRuleDialog(entry: entry, index: index),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              IconButton(
                icon: Icon(Icons.delete_rounded, color: AppColors.error, size: 20),
                onPressed: () => _delete(index),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PortTriggerFormDialog extends StatefulWidget {
  final PortTriggerEntry? entry;
  final int? index;
  final VoidCallback onSave;

  const PortTriggerFormDialog({
    super.key,
    this.entry,
    this.index,
    required this.onSave,
  });

  @override
  State<PortTriggerFormDialog> createState() => _PortTriggerFormDialogState();
}

class _PortTriggerFormDialogState extends State<PortTriggerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _trPortCtrl;
  late TextEditingController _inPortCtrl;
  int _trProtocol = 2; // TCP
  int _inProtocol = 2; // TCP
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    _trPortCtrl = TextEditingController(text: widget.entry?.triggerPort ?? '');
    _inPortCtrl = TextEditingController(text: widget.entry?.incomingPorts ?? '');
    _trProtocol = widget.entry?.triggerProtocol ?? 2;
    _inProtocol = widget.entry?.incomingProtocol ?? 2;
    _enabled = widget.entry?.enabled ?? true;
  }

  @override
  void dispose() {
    _trPortCtrl.dispose();
    _inPortCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final entry = PortTriggerEntry(
      triggerPort: _trPortCtrl.text.trim(),
      triggerProtocol: _trProtocol,
      incomingPorts: _inPortCtrl.text.trim(),
      incomingProtocol: _inProtocol,
      enabled: _enabled,
    );

    final ok = await context.read<PortTriggeringController>().saveRule(
      dash.repository!,
      dash.session!,
      entry,
      index: widget.index,
    );

    if (!mounted) return;
    final ctrl = context.read<PortTriggeringController>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? (ctrl.successMessage ?? 'Rule saved') : (ctrl.error ?? 'Save failed')),
      backgroundColor: ok ? AppColors.online : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
    ctrl.clearMessages();

    if (ok) {
      widget.onSave();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entry != null;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(isEdit ? 'Edit Port Trigger' : 'Add Port Trigger', style: AppTextStyle.heading3),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _trPortCtrl,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'Trigger Port',
                  hintText: 'e.g. 6112',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter trigger port';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text('Trigger Protocol', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 4),
              DropdownButtonFormField<int>(
                value: _trProtocol,
                dropdownColor: AppColors.surface,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('ALL')),
                  DropdownMenuItem(value: 2, child: Text('TCP')),
                  DropdownMenuItem(value: 3, child: Text('UDP')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _trProtocol = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _inPortCtrl,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'Incoming Ports',
                  hintText: 'e.g. 6112 or 6000-6100',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter incoming ports';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text('Incoming Protocol', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 4),
              DropdownButtonFormField<int>(
                value: _inProtocol,
                dropdownColor: AppColors.surface,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('ALL')),
                  DropdownMenuItem(value: 2, child: Text('TCP')),
                  DropdownMenuItem(value: 3, child: Text('UDP')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _inProtocol = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Enabled Status', style: TextStyle(color: AppColors.textPrimary)),
                  const Spacer(),
                  Switch(
                    value: _enabled,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _enabled = val),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        Consumer<PortTriggeringController>(
          builder: (_, ctrl, __) => ElevatedButton(
            onPressed: ctrl.isSaving ? null : _submit,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: ctrl.isSaving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Save'),
          ),
        ),
      ],
    );
  }
}
