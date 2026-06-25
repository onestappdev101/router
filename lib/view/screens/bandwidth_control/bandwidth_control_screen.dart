import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/app_state.dart';
import '../../../data/models/bandwidth_rule_entry.dart';
import '../../../data/models/bandwidth_settings.dart';
import '../../../provider/controllers/bandwidth_controller.dart';
import '../../../provider/controllers/dashboard_controller.dart';

class BandwidthControlScreen extends StatefulWidget {
  const BandwidthControlScreen({super.key});

  @override
  State<BandwidthControlScreen> createState() => _BandwidthControlScreenState();
}

class _BandwidthControlScreenState extends State<BandwidthControlScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<BandwidthController>().currentTabIndex = _tabController.index;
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
    final ctrl = context.read<BandwidthController>();
    ctrl.fetchSettings(dash.repository!, dash.session!);
    ctrl.fetchRules(dash.repository!, dash.session!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'Bandwidth Control',
          style: AppTextStyle.heading2.copyWith(color: AppColors.textPrimary),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Control Settings'),
            Tab(text: 'Rules List'),
          ],
        ),
      ),
      body: Consumer<BandwidthController>(
        builder: (_, ctrl, _) => TabBarView(
          controller: _tabController,
          children: [
            _SettingsTab(ctrl: ctrl, onRefresh: _load),
            _RulesTab(ctrl: ctrl, onRefresh: _load),
          ],
        ),
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  final BandwidthController ctrl;
  final VoidCallback onRefresh;

  const _SettingsTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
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
            ElevatedButton(onPressed: onRefresh, child: const Text('Retry')),
          ],
        ),
      );
    }

    final settings = ctrl.settings;
    return Column(
      children: [
        if (ctrl.successMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.green.shade800,
            child: Text(ctrl.successMessage!, style: const TextStyle(color: Colors.white)),
          ),
        if (ctrl.error != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.red.shade800,
            child: Text(ctrl.error!, style: const TextStyle(color: Colors.white)),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _SettingsForm(
              settings: settings,
              onSave: (updated) {
                final dash = Provider.of<DashboardController>(context, listen: false);
                ctrl.saveSettings(dash.repository!, dash.session!, updated);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsForm extends StatefulWidget {
  final BandwidthSettings settings;
  final ValueChanged<BandwidthSettings> onSave;

  const _SettingsForm({required this.settings, required this.onSave});

  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  late TextEditingController _upCtrl;
  late TextEditingController _downCtrl;
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    _upCtrl = TextEditingController(text: widget.settings.upBandwidth.toString());
    _downCtrl = TextEditingController(text: widget.settings.downBandwidth.toString());
    _enabled = widget.settings.enabled;
  }

  @override
  void dispose() {
    _upCtrl.dispose();
    _downCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: Text('Enable Bandwidth Control',
              style: TextStyle(color: AppColors.textPrimary)),
          value: _enabled,
          onChanged: (v) => setState(() => _enabled = v),
          activeThumbColor: AppColors.primary,
        ),
        const SizedBox(height: 24),
        Text('Egress Bandwidth (Upstream — Kbps)',
            style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: _upCtrl,
          keyboardType: TextInputType.number,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. 512',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: 24),
        Text('Ingress Bandwidth (Downstream — Kbps)',
            style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: _downCtrl,
          keyboardType: TextInputType.number,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. 2048',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              widget.onSave(BandwidthSettings(
                enabled: _enabled,
                upBandwidth: int.tryParse(_upCtrl.text) ?? 0,
                downBandwidth: int.tryParse(_downCtrl.text) ?? 0,
              ));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save Settings'),
          ),
        ),
      ],
    );
  }
}

class _RulesTab extends StatelessWidget {
  final BandwidthController ctrl;
  final VoidCallback onRefresh;

  const _RulesTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.rulesState == AppState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (ctrl.rulesState == AppState.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error: ${ctrl.error}', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRefresh, child: const Text('Retry')),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (ctrl.successMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.green.shade800,
            child: Text(ctrl.successMessage!, style: const TextStyle(color: Colors.white)),
          ),
        if (ctrl.error != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.red.shade800,
            child: Text(ctrl.error!, style: const TextStyle(color: Colors.white)),
          ),
        _buildToolbar(context),
        Expanded(child: _buildList(context)),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: onRefresh,
            tooltip: 'Refresh',
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () => _confirmDeleteAll(context),
            tooltip: 'Delete All',
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _showAddEditDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Rule'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    if (ctrl.rules.isEmpty) {
      return Center(
          child: Text('No bandwidth rules configured.',
              style: TextStyle(color: AppColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: ctrl.rules.length,
      itemBuilder: (_, i) {
        final rule = ctrl.rules[i];
        return Card(
          color: AppColors.surfaceCard,
          child: ListTile(
            title: Text(
              '${rule.ipRange}  •  ${rule.protocolLabel}',
              style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
            ),
            subtitle: Text(
              'Port: ${rule.portRange}  •  Up: ${rule.minUp}-${rule.maxUp}  Down: ${rule.minDown}-${rule.maxDown}',
              style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.toggle_on,
                    color: rule.enabled ? Colors.green : AppColors.textSecondary,
                    size: 24,
                  ),
                  onPressed: () {
                    final dash = Provider.of<DashboardController>(context, listen: false);
                    ctrl.toggleRule(
                      dash.repository!,
                      dash.session!,
                      id: rule.id,
                      enabled: !rule.enabled,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () => _confirmDelete(context, i),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete All Rules',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Delete all bandwidth control rules?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.deleteAllRules(dash.repository!, dash.session!);
            },
            child: const Text('Delete All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Rule',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Delete this bandwidth rule?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.deleteRule(dash.repository!, dash.session!, index);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddEditDialog(BuildContext context) {
    final startIpCtrl = TextEditingController();
    final endIpCtrl = TextEditingController();
    final startPortCtrl = TextEditingController(text: '1');
    final endPortCtrl = TextEditingController(text: '65535');
    int protocol = 0;
    final minUpCtrl = TextEditingController();
    final maxUpCtrl = TextEditingController();
    final minDownCtrl = TextEditingController();
    final maxDownCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('Add Bandwidth Rule',
              style: TextStyle(color: AppColors.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _BwTextField(label: 'Start IP', controller: startIpCtrl),
                const SizedBox(height: 12),
                _BwTextField(label: 'End IP', controller: endIpCtrl),
                const SizedBox(height: 12),
                _BwTextField(label: 'Start Port', controller: startPortCtrl, numeric: true),
                const SizedBox(height: 12),
                _BwTextField(label: 'End Port', controller: endPortCtrl, numeric: true),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: protocol,
                  dropdownColor: AppColors.surface,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Protocol',
                    labelStyle: TextStyle(color: AppColors.textSecondary),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('ALL')),
                    DropdownMenuItem(value: 6, child: Text('TCP')),
                    DropdownMenuItem(value: 17, child: Text('UDP')),
                  ],
                  onChanged: (v) => setDialogState(() => protocol = v ?? 0),
                ),
                const SizedBox(height: 12),
                _BwTextField(label: 'Min Upstream (Kbps)', controller: minUpCtrl, numeric: true),
                const SizedBox(height: 12),
                _BwTextField(label: 'Max Upstream (Kbps)', controller: maxUpCtrl, numeric: true),
                const SizedBox(height: 12),
                _BwTextField(label: 'Min Downstream (Kbps)', controller: minDownCtrl, numeric: true),
                const SizedBox(height: 12),
                _BwTextField(label: 'Max Downstream (Kbps)', controller: maxDownCtrl, numeric: true),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                final dash = Provider.of<DashboardController>(context, listen: false);
                ctrl.saveRule(
                  dash.repository!,
                  dash.session!,
                  BandwidthRuleEntry(
                    id: 0,
                    startIp: startIpCtrl.text,
                    endIp: endIpCtrl.text,
                    startPort: int.tryParse(startPortCtrl.text) ?? 1,
                    endPort: int.tryParse(endPortCtrl.text) ?? 65535,
                    protocol: protocol,
                    minUp: int.tryParse(minUpCtrl.text) ?? 0,
                    maxUp: int.tryParse(maxUpCtrl.text) ?? 0,
                    minDown: int.tryParse(minDownCtrl.text) ?? 0,
                    maxDown: int.tryParse(maxDownCtrl.text) ?? 0,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BwTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool numeric;

  const _BwTextField({
    required this.label,
    required this.controller,
    this.numeric = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.textSecondary),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
      ),
    );
  }
}
