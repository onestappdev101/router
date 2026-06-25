import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/parental_control_model.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/parental_control_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class ParentalControlScreen extends StatefulWidget {
  const ParentalControlScreen({super.key});

  @override
  State<ParentalControlScreen> createState() => _ParentalControlScreenState();
}

class _ParentalControlScreenState extends State<ParentalControlScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _parentMacCtrl;
  bool _parentalEnabled = false;
  bool _populated = false;

  @override
  void initState() {
    super.initState();
    _parentMacCtrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _parentMacCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<ParentalControlController>().fetchData(dash.repository!, dash.session!).then((_) {
        _populateFields();
      });
    }
  }

  void _populateFields() {
    if (!mounted || _populated) return;
    final config = context.read<ParentalControlController>().config;
    if (config == null) return;
    setState(() {
      _populated = true;
      _parentalEnabled = config.enabled;
      _parentMacCtrl.text = config.parentMac;
    });
  }

  Future<void> _saveGlobalConfig() async {
    if (!_formKey.currentState!.validate()) return;

    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final config = ParentalControlConfig(
      enabled: _parentalEnabled,
      parentMac: _parentMacCtrl.text.trim().toUpperCase(),
      managingMac: context.read<ParentalControlController>().config?.managingMac ?? '',
    );

    final ok = await context.read<ParentalControlController>().saveConfig(dash.repository!, dash.session!, config);
    if (!mounted) return;
    final ctrl = context.read<ParentalControlController>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? (ctrl.successMessage ?? 'Settings saved') : (ctrl.error ?? 'Save failed')),
      backgroundColor: ok ? AppColors.online : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
    ctrl.clearMessages();
  }

  Future<void> _deleteRule(int index) async {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Rule', style: AppTextStyle.heading3),
        content: const Text('Are you sure you want to delete this parental control rule?'),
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
      final ok = await context.read<ParentalControlController>().deleteRule(dash.repository!, dash.session!, index);
      if (!mounted) return;
      final ctrl = context.read<ParentalControlController>();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? (ctrl.successMessage ?? 'Rule deleted') : (ctrl.error ?? 'Delete failed')),
        backgroundColor: ok ? AppColors.online : AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      ctrl.clearMessages();
    }
  }

  Future<void> _deleteAllRules() async {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete All', style: AppTextStyle.heading3),
        content: const Text('Are you sure you want to delete ALL parental control rules?'),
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
      final ok = await context.read<ParentalControlController>().deleteAllRules(dash.repository!, dash.session!);
      if (!mounted) return;
      final ctrl = context.read<ParentalControlController>();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? (ctrl.successMessage ?? 'All rules deleted') : (ctrl.error ?? 'Action failed')),
        backgroundColor: ok ? AppColors.online : AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      ctrl.clearMessages();
    }
  }

  void _showRuleDialog({ParentalControlRule? entry, int? index}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ParentalControlRuleFormDialog(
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
        title: Text('Parental Control', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: _load,
            tooltip: 'Refresh',
          ),
          Consumer<ParentalControlController>(
            builder: (_, ctrl, _) => ctrl.isSaving
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                  )
                : TextButton(
                    style: ButtonStyle(
                      overlayColor: MaterialStateProperty.all(AppColors.primary.withValues(alpha: 0.1)),
                    ),
                    onPressed: _saveGlobalConfig,
                    child: Text('Save', style: AppTextStyle.label.copyWith(color: AppColors.primary)),
                  ),
          ),
          SizedBox(width: 12,)
        ],
      ),
      body: Consumer<ParentalControlController>(
        builder: (_, ctrl, _) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Global Settings Card
                DashboardCardShell(
                  title: 'Global Configuration',
                  icon: Icons.shield_rounded,
                  iconColor: AppColors.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Control internet access rules for child devices and specify the parent device that is exempted from all restrictions.',
                        style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      Divider(height: 24, color: AppColors.border),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Parental Control Status', style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
                              const SizedBox(height: 2),
                              Text(
                                _parentalEnabled ? 'Active / Enabled' : 'Disabled',
                                style: AppTextStyle.caption.copyWith(
                                  color: _parentalEnabled ? AppColors.online : AppColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Switch(
                            value: _parentalEnabled,
                            activeThumbColor: AppColors.primary,
                            onChanged: (val) => setState(() => _parentalEnabled = val),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _parentMacCtrl,
                        keyboardType: TextInputType.text,
                        decoration: const InputDecoration(
                          labelText: 'MAC Address of Parent PC',
                          hintText: 'e.g. 00-24-32-B0-68-E9',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.laptop_rounded),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter parent MAC address';
                          }
                          // Standard MAC regex
                          final regex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
                          if (!regex.hasMatch(val.trim())) {
                            return 'Invalid MAC address format (use AA-BB-CC-DD-EE-FF)';
                          }
                          return null;
                        },
                      ),
                      if (ctrl.config?.managingMac.isNotEmpty == true) ...[
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _parentMacCtrl.text = ctrl.config!.managingMac;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your Managing Device MAC:',
                                        style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        ctrl.config!.managingMac,
                                        style: AppTextStyle.caption.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'Use This',
                                  style: AppTextStyle.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Child Rules Section Header
                Row(
                  children: [
                    Text('Access Rules', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
                    const Spacer(),
                    if (ctrl.rules.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.delete_sweep_rounded, color: AppColors.error),
                        onPressed: _deleteAllRules,
                        tooltip: 'Delete All Rules',
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                
                if (ctrl.rules.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.family_restroom_rounded, size: 40, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          'No parental control rules configured',
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Click the + button to add access restrictions for child devices.',
                          textAlign: TextAlign.center,
                          style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  ...ctrl.rules.asMap().entries.map((e) => _buildRuleCard(e.value, e.key)),
              ],
            ),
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

  Widget _buildRuleCard(ParentalControlRule rule, int index) {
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
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.child_care_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.description.isEmpty ? 'Child Rule' : rule.description,
                      style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rule.childMac.isEmpty ? 'All other LAN devices' : 'Child MAC: ${rule.childMac}',
                      style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (rule.enabled ? AppColors.online : AppColors.textSecondary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  rule.enabled ? 'Enabled' : 'Disabled',
                  style: AppTextStyle.caption.copyWith(
                    color: rule.enabled ? AppColors.online : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 24, color: AppColors.border),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule: ${rule.scheduleName}',
                      style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Blocked Web: ${rule.urls.isEmpty ? "None" : rule.urls.join(", ")}',
                      style: AppTextStyle.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.edit_rounded, color: AppColors.primary, size: 20),
                onPressed: () => _showRuleDialog(entry: rule, index: index),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              IconButton(
                icon: Icon(Icons.delete_rounded, color: AppColors.error, size: 20),
                onPressed: () => _deleteRule(index),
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

class ParentalControlRuleFormDialog extends StatefulWidget {
  final ParentalControlRule? entry;
  final int? index;
  final VoidCallback onSave;

  const ParentalControlRuleFormDialog({
    super.key,
    this.entry,
    this.index,
    required this.onSave,
  });

  @override
  State<ParentalControlRuleFormDialog> createState() => _ParentalControlRuleFormDialogState();
}

class _ParentalControlRuleFormDialogState extends State<ParentalControlRuleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _childMacCtrl;
  late TextEditingController _descriptionCtrl;
  late List<TextEditingController> _urlCtrls;
  bool _enabled = true;
  String? _selectedLanDevice;

  @override
  void initState() {
    super.initState();
    _childMacCtrl = TextEditingController(text: widget.entry?.childMac ?? '');
    _descriptionCtrl = TextEditingController(text: widget.entry?.description ?? '');
    _enabled = widget.entry?.enabled ?? true;

    _urlCtrls = List.generate(8, (i) {
      final initialVal = (widget.entry != null && widget.entry!.urls.length > i)
          ? widget.entry!.urls[i]
          : '';
      return TextEditingController(text: initialVal);
    });
  }

  @override
  void dispose() {
    _childMacCtrl.dispose();
    _descriptionCtrl.dispose();
    for (final c in _urlCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    // Collect non-empty URLs
    final urls = <String>[];
    for (final c in _urlCtrls) {
      final val = c.text.trim();
      if (val.isNotEmpty) {
        urls.add(val);
      }
    }

    final rule = ParentalControlRule(
      childMac: _childMacCtrl.text.trim().toUpperCase(),
      description: _descriptionCtrl.text.trim(),
      scheduleIndex: widget.entry?.scheduleIndex ?? 255,
      scheduleName: widget.entry?.scheduleName ?? 'Permanent',
      enabled: _enabled,
      urls: urls,
    );

    final ok = await context.read<ParentalControlController>().saveRule(
      dash.repository!,
      dash.session!,
      rule,
      index: widget.index,
    );

    if (!mounted) return;
    final ctrl = context.read<ParentalControlController>();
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
    final ctrl = context.read<ParentalControlController>();

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(isEdit ? 'Edit Control Rule' : 'Add Control Rule', style: AppTextStyle.heading3),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LAN Devices dropdown helper
                if (ctrl.lanDevices.isNotEmpty && !isEdit) ...[
                  Text('Select Child from LAN Devices', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    dropdownColor: AppColors.surface,
                    value: _selectedLanDevice,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: ctrl.lanDevices.map((d) {
                      final label = '${d['name']} (${d['mac']})';
                      return DropdownMenuItem<String>(
                        value: d['mac'],
                        child: Text(label, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedLanDevice = val;
                          _childMacCtrl.text = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextFormField(
                  controller: _childMacCtrl,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    labelText: 'Child MAC Address',
                    hintText: 'e.g. 00-24-32-B0-68-E9 (or empty for all)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    if (val != null && val.trim().isNotEmpty) {
                      final regex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
                      if (!regex.hasMatch(val.trim())) {
                        return 'Invalid MAC address format (use AA-BB-CC-DD-EE-FF)';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionCtrl,
                  keyboardType: TextInputType.text,
                  maxLength: 16,
                  decoration: const InputDecoration(
                    labelText: 'Rule Description',
                    hintText: 'e.g. Block Game or Social',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Text('Allowed Websites (Domains)', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Text('Enter target domains to block/allow (rules match domain suffix)', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                const SizedBox(height: 12),
                ...List.generate(4, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _urlCtrls[i * 2],
                            decoration: InputDecoration(
                              labelText: 'Website ${i * 2 + 1}',
                              hintText: 'e.g. facebook.com',
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _urlCtrls[i * 2 + 1],
                            decoration: InputDecoration(
                              labelText: 'Website ${i * 2 + 2}',
                              hintText: 'e.g. youtube.com',
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Rule Enabled Status', style: TextStyle(color: AppColors.textPrimary)),
                    const Spacer(),
                    Switch(
                      value: _enabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) => setState(() => _enabled = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        Consumer<ParentalControlController>(
          builder: (_, ctrl, _) => ElevatedButton(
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
