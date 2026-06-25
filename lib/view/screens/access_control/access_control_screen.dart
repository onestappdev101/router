import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/ac_schedule_entry.dart';
import '../../../data/models/ac_target_entry.dart';
import '../../../data/models/ac_host_entry.dart';
import '../../../data/models/ac_rule_entry.dart';
import '../../../provider/controllers/access_control_controller.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../common_widgets/empty_state_widget.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class AccessControlScreen extends StatefulWidget {
  const AccessControlScreen({super.key});

  @override
  State<AccessControlScreen> createState() => _AccessControlScreenState();
}

class _AccessControlScreenState extends State<AccessControlScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      final ctrl = context.read<AccessControlController>();
      if (_tabController.index != ctrl.currentTabIndex) {
        ctrl.setTabIndex(_tabController.index);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    final ctrl = context.read<AccessControlController>();
    ctrl.fetchSchedules(dash.repository!, dash.session!);
    ctrl.fetchTargets(dash.repository!, dash.session!);
    ctrl.fetchHosts(dash.repository!, dash.session!);
    ctrl.fetchRules(dash.repository!, dash.session!);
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
        title: Text('Access Control', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Schedule'),
            Tab(text: 'Target'),
            Tab(text: 'Host'),
            Tab(text: 'Rule'),
          ],
        ),
      ),
      body: Consumer<AccessControlController>(
        builder: (_, ctrl, __) => TabBarView(
          controller: _tabController,
          children: [
            _ScheduleTab(ctrl: ctrl, onRefresh: _load),
            _TargetTab(ctrl: ctrl, onRefresh: _load),
            _HostTab(ctrl: ctrl, onRefresh: _load),
            _RuleTab(ctrl: ctrl, onRefresh: _load),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Schedule Tab
// ---------------------------------------------------------------------------

class _ScheduleTab extends StatelessWidget {
  final AccessControlController ctrl;
  final VoidCallback onRefresh;

  const _ScheduleTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.state == AppState.loading) return const AppLoadingWidget();
    if (ctrl.error != null && ctrl.schedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load schedules', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            ),
          ],
        ),
      );
    }
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DashboardCardShell(
              title: 'Time Schedules',
              icon: Icons.schedule_rounded,
              iconColor: AppColors.primary,
              child: Text(
                'Define time periods to control when access rules are active.',
                style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            if (ctrl.schedules.isEmpty)
              _emptyState('No schedules defined', 'Tap + to add a time schedule.')
            else
              ...ctrl.schedules.asMap().entries.map(
                    (e) => _buildCard(
                      context: context,
                      title: e.value.name,
                      subtitle: '${e.value.daysLabel}  ${e.value.timeLabel}',
                      icon: Icons.schedule_rounded,
                      onEdit: () => _showScheduleDialog(context, entry: e.value, index: e.key),
                      onDelete: () => _confirmDelete(context, 'schedule', e.key, () => ctrl.deleteSchedule(
                        Provider.of<DashboardController>(context, listen: false).repository!,
                        Provider.of<DashboardController>(context, listen: false).session!,
                        e.key,
                      )),
                    ),
                  ),
            const SizedBox(height: 80),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showScheduleDialog(context),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

void _showScheduleDialog(BuildContext context, {AcScheduleEntry? entry, int? index}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _ScheduleFormDialog(entry: entry, index: index),
  );
}

class _ScheduleFormDialog extends StatefulWidget {
  final AcScheduleEntry? entry;
  final int? index;
  const _ScheduleFormDialog({this.entry, this.index});

  @override
  State<_ScheduleFormDialog> createState() => _ScheduleFormDialogState();
}

class _ScheduleFormDialogState extends State<_ScheduleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _startCtrl;
  late TextEditingController _endCtrl;
  late int _dayMask;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.entry?.name ?? '');
    _startCtrl = TextEditingController(text: widget.entry?.startTime ?? '');
    _endCtrl = TextEditingController(text: widget.entry?.endTime ?? '');
    _dayMask = widget.entry?.dayMask ?? 0;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  static const _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _masks = [1, 2, 4, 8, 16, 32, 64];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    final entry = AcScheduleEntry(
      name: _nameCtrl.text.trim(),
      dayMask: _dayMask,
      startTime: _startCtrl.text.trim(),
      endTime: _endCtrl.text.trim(),
    );
    final ctrl = context.read<AccessControlController>();
    final ok = await ctrl.saveSchedule(dash.repository!, dash.session!, entry, index: widget.index);
    if (!mounted) return;
    _showResult(context, ok, ctrl);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entry != null;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(isEdit ? 'Edit Schedule' : 'Add Schedule', style: AppTextStyle.heading3),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Schedule Name', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            Text('Days', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: List.generate(7, (i) => FilterChip(
                label: Text(_days[i], style: const TextStyle(fontSize: 12)),
                selected: _dayMask & _masks[i] != 0,
                onSelected: (sel) => setState(() {
                  if (sel) { _dayMask |= _masks[i]; } else { _dayMask &= ~_masks[i]; }
                }),
                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                checkmarkColor: AppColors.primary,
                backgroundColor: AppColors.surfaceCard,
              )),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _startCtrl,
                    decoration: const InputDecoration(labelText: 'Start (HHMM)', border: OutlineInputBorder(), hintText: '0800'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _endCtrl,
                    decoration: const InputDecoration(labelText: 'End (HHMM)', border: OutlineInputBorder(), hintText: '2359'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
        ),
        Consumer<AccessControlController>(
          builder: (_, c, __) => ElevatedButton(
            onPressed: c.isSaving ? null : _submit,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: c.isSaving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Save'),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Target Tab
// ---------------------------------------------------------------------------

class _TargetTab extends StatelessWidget {
  final AccessControlController ctrl;
  final VoidCallback onRefresh;
  const _TargetTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.targetState == AppState.loading) return const AppLoadingWidget();
    if (ctrl.error != null && ctrl.targets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load targets', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: onRefresh, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry'), style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary)),
          ],
        ),
      );
    }
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DashboardCardShell(
              title: 'Targets',
              icon: Icons.track_changes_rounded,
              iconColor: AppColors.primary,
              child: Text('Define destination targets (IP/Domain) that access rules apply to.', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
            if (ctrl.targets.isEmpty)
              _emptyState('No targets defined', 'Tap + to add a target.')
            else
              ...ctrl.targets.asMap().entries.map(
                    (e) => _buildCard(
                      context: context,
                      title: e.value.name,
                      subtitle: '${e.value.typeLabel}: ${e.value.ipLabel} | ${e.value.portLabel} | ${e.value.protocolLabel}',
                      icon: Icons.track_changes_rounded,
                      onEdit: () => _showTargetDialog(context, entry: e.value, index: e.key),
                      onDelete: () => _confirmDelete(context, 'target', e.key, () => ctrl.deleteTarget(
                        Provider.of<DashboardController>(context, listen: false).repository!,
                        Provider.of<DashboardController>(context, listen: false).session!, e.key)),
                    ),
                  ),
            const SizedBox(height: 80),
          ],
        ),
        Positioned(
          right: 16, bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showTargetDialog(context),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

void _showTargetDialog(BuildContext context, {AcTargetEntry? entry, int? index}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _TargetFormDialog(entry: entry, index: index),
  );
}

class _TargetFormDialog extends StatefulWidget {
  final AcTargetEntry? entry;
  final int? index;
  const _TargetFormDialog({this.entry, this.index});

  @override
  State<_TargetFormDialog> createState() => _TargetFormDialogState();
}

class _TargetFormDialogState extends State<_TargetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _ipStartCtrl;
  late TextEditingController _ipEndCtrl;
  late TextEditingController _portStartCtrl;
  late TextEditingController _portEndCtrl;
  int _protocol = 0;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.entry?.name ?? '');
    _ipStartCtrl = TextEditingController(text: widget.entry?.ipStart ?? '');
    _ipEndCtrl = TextEditingController(text: widget.entry?.ipEnd ?? '');
    _portStartCtrl = TextEditingController(text: widget.entry?.portStart.toString() ?? '1');
    _portEndCtrl = TextEditingController(text: widget.entry?.portEnd.toString() ?? '65535');
    _protocol = widget.entry?.protocol ?? 0;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ipStartCtrl.dispose();
    _ipEndCtrl.dispose();
    _portStartCtrl.dispose();
    _portEndCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    final entry = AcTargetEntry(
      type: 1,
      name: _nameCtrl.text.trim(),
      description: '',
      ipStart: _ipStartCtrl.text.trim(),
      ipEnd: _ipEndCtrl.text.trim(),
      portStart: int.tryParse(_portStartCtrl.text.trim()) ?? 1,
      portEnd: int.tryParse(_portEndCtrl.text.trim()) ?? 65535,
      protocol: _protocol,
    );
    final ctrl = context.read<AccessControlController>();
    final ok = await ctrl.saveTarget(dash.repository!, dash.session!, entry, index: widget.index);
    if (!mounted) return;
    _showResult(context, ok, ctrl);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.entry != null ? 'Edit Target' : 'Add Target', style: AppTextStyle.heading3),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Target Name', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(controller: _ipStartCtrl, decoration: const InputDecoration(labelText: 'IP Start', border: OutlineInputBorder(), hintText: '192.168.0.100'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null)),
              const SizedBox(width: 8),
              Expanded(child: TextFormField(controller: _ipEndCtrl, decoration: const InputDecoration(labelText: 'IP End', border: OutlineInputBorder(), hintText: '192.168.0.200'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(controller: _portStartCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Port Start', border: OutlineInputBorder(), hintText: '1'))),
              const SizedBox(width: 8),
              Expanded(child: TextFormField(controller: _portEndCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Port End', border: OutlineInputBorder(), hintText: '65535'))),
            ]),
            const SizedBox(height: 12),
            Text('Protocol', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            DropdownButtonFormField<int>(
              value: _protocol,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
              items: const [
                DropdownMenuItem(value: 0, child: Text('ALL')),
                DropdownMenuItem(value: 6, child: Text('TCP')),
                DropdownMenuItem(value: 17, child: Text('UDP')),
              ],
              onChanged: (v) { if (v != null) setState(() => _protocol = v); },
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
        Consumer<AccessControlController>(builder: (_, c, __) => ElevatedButton(
          onPressed: c.isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: c.isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
        )),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Host Tab
// ---------------------------------------------------------------------------

class _HostTab extends StatelessWidget {
  final AccessControlController ctrl;
  final VoidCallback onRefresh;
  const _HostTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.hostState == AppState.loading) return const AppLoadingWidget();
    if (ctrl.error != null && ctrl.hosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load hosts', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: onRefresh, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry'), style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary)),
          ],
        ),
      );
    }
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DashboardCardShell(
              title: 'Hosts / LAN Devices',
              icon: Icons.computer_rounded,
              iconColor: AppColors.primary,
              child: Text('Define LAN hosts by IP or MAC address for access rules.', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
            if (ctrl.hosts.isEmpty)
              _emptyState('No hosts defined', 'Tap + to add a host.')
            else
              ...ctrl.hosts.asMap().entries.map(
                    (e) => _buildCard(
                      context: context,
                      title: e.value.name,
                      subtitle: '${e.value.typeLabel}: ${e.value.addressLabel}',
                      icon: Icons.computer_rounded,
                      onEdit: () => _showHostDialog(context, entry: e.value, index: e.key),
                      onDelete: () => _confirmDelete(context, 'host', e.key, () => ctrl.deleteHost(
                        Provider.of<DashboardController>(context, listen: false).repository!,
                        Provider.of<DashboardController>(context, listen: false).session!, e.key)),
                    ),
                  ),
            const SizedBox(height: 80),
          ],
        ),
        Positioned(
          right: 16, bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showHostDialog(context),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

void _showHostDialog(BuildContext context, {AcHostEntry? entry, int? index}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _HostFormDialog(entry: entry, index: index),
  );
}

class _HostFormDialog extends StatefulWidget {
  final AcHostEntry? entry;
  final int? index;
  const _HostFormDialog({this.entry, this.index});

  @override
  State<_HostFormDialog> createState() => _HostFormDialogState();
}

class _HostFormDialogState extends State<_HostFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _ipStartCtrl;
  late TextEditingController _ipEndCtrl;
  late TextEditingController _macCtrl;
  int _type = 1;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.entry?.name ?? '');
    _ipStartCtrl = TextEditingController(text: widget.entry?.ipStart ?? '');
    _ipEndCtrl = TextEditingController(text: widget.entry?.ipEnd ?? '');
    _macCtrl = TextEditingController(text: widget.entry?.macAddress ?? '');
    _type = widget.entry?.type ?? 1;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ipStartCtrl.dispose();
    _ipEndCtrl.dispose();
    _macCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    final entry = AcHostEntry(
      type: _type,
      name: _nameCtrl.text.trim(),
      ipStart: _ipStartCtrl.text.trim(),
      ipEnd: _ipEndCtrl.text.trim(),
      macAddress: _macCtrl.text.trim(),
    );
    final ctrl = context.read<AccessControlController>();
    final ok = await ctrl.saveHost(dash.repository!, dash.session!, entry, index: widget.index);
    if (!mounted) return;
    _showResult(context, ok, ctrl);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.entry != null ? 'Edit Host' : 'Add Host', style: AppTextStyle.heading3),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Host Name', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
            const SizedBox(height: 12),
            Text('Host Type', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            DropdownButtonFormField<int>(
              value: _type,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
              items: const [
                DropdownMenuItem(value: 1, child: Text('IP Address')),
                DropdownMenuItem(value: 2, child: Text('MAC Address')),
              ],
              onChanged: (v) { if (v != null) setState(() => _type = v); },
            ),
            const SizedBox(height: 12),
            if (_type == 1) ...[
              Row(children: [
                Expanded(child: TextFormField(controller: _ipStartCtrl, decoration: const InputDecoration(labelText: 'IP Start', border: OutlineInputBorder(), hintText: '192.168.0.100'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null)),
                const SizedBox(width: 8),
                Expanded(child: TextFormField(controller: _ipEndCtrl, decoration: const InputDecoration(labelText: 'IP End', border: OutlineInputBorder(), hintText: '192.168.0.200'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null)),
              ]),
            ] else ...[
              TextFormField(controller: _macCtrl, decoration: const InputDecoration(labelText: 'MAC Address', border: OutlineInputBorder(), hintText: '00-11-22-33-44-55', helperText: 'Format: XX-XX-XX-XX-XX-XX'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
        Consumer<AccessControlController>(builder: (_, c, __) => ElevatedButton(
          onPressed: c.isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: c.isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
        )),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Rule Tab
// ---------------------------------------------------------------------------

class _RuleTab extends StatelessWidget {
  final AccessControlController ctrl;
  final VoidCallback onRefresh;
  const _RuleTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.ruleState == AppState.loading) return const AppLoadingWidget();
    if (ctrl.error != null && ctrl.rules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load rules', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: onRefresh, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry'), style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary)),
          ],
        ),
      );
    }
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DashboardCardShell(
              title: 'Access Rules',
              icon: Icons.rule_rounded,
              iconColor: AppColors.primary,
              child: Text('Combine hosts, targets, and schedules into access control rules.', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
            if (ctrl.rules.isEmpty)
              _emptyState('No rules defined', 'Tap + to add a rule.')
            else
              ...ctrl.rules.asMap().entries.map(
                    (e) => _buildCard(
                      context: context,
                      title: e.value.name,
                      subtitle: 'Host: ${e.value.hostLabel} | Target: ${e.value.targetLabel} | Time: ${e.value.scheduleLabel}',
                      icon: Icons.rule_rounded,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (e.value.enabled ? AppColors.online : AppColors.textSecondary).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          e.value.enabled ? 'Enabled' : 'Disabled',
                          style: AppTextStyle.caption.copyWith(
                            color: e.value.enabled ? AppColors.online : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      onEdit: () => _showRuleDialog(context, entry: e.value, index: e.key),
                      onDelete: () => _confirmDelete(context, 'rule', e.key, () => ctrl.deleteRule(
                        Provider.of<DashboardController>(context, listen: false).repository!,
                        Provider.of<DashboardController>(context, listen: false).session!, e.key)),
                    ),
                  ),
            const SizedBox(height: 80),
          ],
        ),
        Positioned(
          right: 16, bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showRuleDialog(context),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

void _showRuleDialog(BuildContext context, {AcRuleEntry? entry, int? index}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _RuleFormDialog(entry: entry, index: index),
  );
}

class _RuleFormDialog extends StatefulWidget {
  final AcRuleEntry? entry;
  final int? index;
  const _RuleFormDialog({this.entry, this.index});

  @override
  State<_RuleFormDialog> createState() => _RuleFormDialogState();
}

class _RuleFormDialogState extends State<_RuleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  int _hostIdx = 255;
  int _targetIdx = 255;
  int _schedIdx = 255;
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.entry?.name ?? '');
    _hostIdx = widget.entry?.hostIndex ?? 255;
    _targetIdx = widget.entry?.targetIndex ?? 255;
    _schedIdx = widget.entry?.scheduleIndex ?? 255;
    _enabled = widget.entry?.enabled ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;
    final entry = AcRuleEntry(
      name: _nameCtrl.text.trim(),
      hostIndex: _hostIdx,
      targetIndex: _targetIdx,
      scheduleIndex: _schedIdx,
      hostName: '',
      targetName: '',
      scheduleName: '',
      enabled: _enabled,
    );
    final ctrl = context.read<AccessControlController>();
    final ok = await ctrl.saveRule(dash.repository!, dash.session!, entry, index: widget.index);
    if (!mounted) return;
    _showResult(context, ok, ctrl);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AccessControlController>();
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.entry != null ? 'Edit Rule' : 'Add Rule', style: AppTextStyle.heading3),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Rule Name', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
            const SizedBox(height: 12),
            Text('Host (LAN Device)', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            DropdownButtonFormField<int>(
              value: _hostIdx,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
              items: [
                const DropdownMenuItem(value: 255, child: Text('Any Host')),
                ...ctrl.hosts.asMap().entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value.name))),
              ],
              onChanged: (v) { if (v != null) setState(() => _hostIdx = v); },
            ),
            const SizedBox(height: 12),
            Text('Target', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            DropdownButtonFormField<int>(
              value: _targetIdx,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
              items: [
                const DropdownMenuItem(value: 255, child: Text('Any Target')),
                ...ctrl.targets.asMap().entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value.name))),
              ],
              onChanged: (v) { if (v != null) setState(() => _targetIdx = v); },
            ),
            const SizedBox(height: 12),
            Text('Schedule', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            DropdownButtonFormField<int>(
              value: _schedIdx,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
              items: [
                const DropdownMenuItem(value: 255, child: Text('Any Time')),
                ...ctrl.schedules.asMap().entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value.name))),
              ],
              onChanged: (v) { if (v != null) setState(() => _schedIdx = v); },
            ),
            const SizedBox(height: 12),
            Row(children: [
              Text('Enabled', style: TextStyle(color: AppColors.textPrimary)),
              const Spacer(),
              Switch(value: _enabled, activeThumbColor: AppColors.primary, onChanged: (v) => setState(() => _enabled = v)),
            ]),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
        Consumer<AccessControlController>(builder: (_, c, __) => ElevatedButton(
          onPressed: c.isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: c.isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
        )),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Widgets
// ---------------------------------------------------------------------------

Widget _buildCard({
  required BuildContext context,
  required String title,
  required String subtitle,
  required IconData icon,
  Widget? trailing,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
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
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
        if (onEdit != null || onDelete != null) ...[
          Divider(height: 24, color: AppColors.border),
          Row(
            children: [
              const Spacer(),
              if (onEdit != null)
                IconButton(
                  icon: Icon(Icons.edit_rounded, color: AppColors.primary, size: 20),
                  onPressed: onEdit,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              if (onDelete != null)
                IconButton(
                  icon: Icon(Icons.delete_rounded, color: AppColors.error, size: 20),
                  onPressed: onDelete,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

Widget _emptyState(String title, String subtitle) {
  return EmptyStateWidget(
    icon: Icons.info_outline_rounded,
    title: title,
    subtitle: subtitle,
  );
}

void _confirmDelete(BuildContext context, String label, int index, Future<bool> Function() deleteFn) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text('Delete $label', style: AppTextStyle.heading3),
      content: Text('Are you sure you want to delete this $label?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), child: const Text('Delete')),
      ],
    ),
  );
  if (confirm == true) {
    final ok = await deleteFn();
    if (!context.mounted) return;
    final ctrl = context.read<AccessControlController>();
    _showResult(context, ok, ctrl);
    ctrl.clearMessages();
  }
}

void _showResult(BuildContext context, bool ok, AccessControlController ctrl) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(ok ? (ctrl.successMessage ?? 'Success') : (ctrl.error ?? 'Action failed')),
    backgroundColor: ok ? AppColors.online : AppColors.error,
    behavior: SnackBarBehavior.floating,
  ));
}
