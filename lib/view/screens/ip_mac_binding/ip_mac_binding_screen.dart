import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/app_state.dart';
import '../../../data/models/binding_entry.dart';
import '../../../provider/controllers/ip_mac_binding_controller.dart';
import '../../../provider/controllers/dashboard_controller.dart';

class IpMacBindingScreen extends StatefulWidget {
  const IpMacBindingScreen({super.key});

  @override
  State<IpMacBindingScreen> createState() => _IpMacBindingScreenState();
}

class _IpMacBindingScreenState extends State<IpMacBindingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<IpMacBindingController>().currentTabIndex = _tabController.index;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _load() async {
    final dash = Provider.of<DashboardController>(context, listen: false);
    debugPrint('[IP-MAC] _load started — repo: ${dash.repository != null}, session: ${dash.session != null}');
    if (dash.repository == null || dash.session == null) {
      debugPrint('[IP-MAC] _load aborted — missing repo or session');
      return;
    }
    final ctrl = context.read<IpMacBindingController>();
    debugPrint('[IP-MAC] fetching ARP list...');
    await ctrl.fetchArpList(dash.repository!, dash.session!);
    debugPrint('[IP-MAC] ARP list done — count: ${ctrl.arpList.length}');
    debugPrint('[IP-MAC] fetching binding entries...');
    await ctrl.fetchBindingEntries(dash.repository!, dash.session!);
    debugPrint('[IP-MAC] binding entries done — count: ${ctrl.bindingEntries.length}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'IP & MAC Binding',
          style: AppTextStyle.heading2.copyWith(color: AppColors.textPrimary),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'ARP List'),
            Tab(text: 'Binding Settings'),
          ],
        ),
      ),
      body: Consumer<IpMacBindingController>(
        builder: (_, ctrl, _) => TabBarView(
          controller: _tabController,
          children: [
            _ArpListTab(ctrl: ctrl, onRefresh: _load),
            _BindingSettingsTab(ctrl: ctrl, onRefresh: _load),
          ],
      ),
    ),
    );
  }
}

class _ArpListTab extends StatelessWidget {
  final IpMacBindingController ctrl;
  final VoidCallback onRefresh;

  const _ArpListTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.arpState == AppState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (ctrl.arpState == AppState.error) {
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.refresh, color: AppColors.textSecondary),
                onPressed: onRefresh,
                tooltip: 'Refresh',
              ),
              const Spacer(),
              Text('${ctrl.arpList.length} device(s)',
                  style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        Expanded(
          child: ctrl.arpList.isEmpty
              ? Center(child: Text('No ARP entries found.', style: TextStyle(color: AppColors.textSecondary)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ctrl.arpList.length,
                  itemBuilder: (_, i) {
                    final entry = ctrl.arpList[i];
                    return Card(
                      color: AppColors.surfaceCard,
                      child: ListTile(
                        title: Text(entry.mac, style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
                        subtitle: Text('${entry.ip}  •  ${entry.statusLabel}',
                            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        trailing: entry.isBound
                            ? IconButton(
                                icon: const Icon(Icons.link_off, color: Colors.red, size: 20),
                                tooltip: 'Unbind',
                                onPressed: () {
                                  final dash = Provider.of<DashboardController>(context, listen: false);
                                  ctrl.unbindArp(dash.repository!, dash.session!, entry.ip, entry.mac);
                                },
                              )
                            : IconButton(
                                icon: const Icon(Icons.link, color: Colors.green, size: 20),
                                tooltip: 'Bind',
                                onPressed: () {
                                  final dash = Provider.of<DashboardController>(context, listen: false);
                                  ctrl.bindArp(dash.repository!, dash.session!, entry.ip, entry.mac);
                                },
                              ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _BindingSettingsTab extends StatelessWidget {
  final IpMacBindingController ctrl;
  final VoidCallback onRefresh;

  const _BindingSettingsTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.bindingState == AppState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (ctrl.bindingState == AppState.error) {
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
            icon: const Icon(Icons.check_circle_outline, color: Colors.green),
            onPressed: () => _confirmBulk(context, 'Enable All',
                () => ctrl.enableAllBindingEntries(
                    Provider.of<DashboardController>(context, listen: false).repository!,
                    Provider.of<DashboardController>(context, listen: false).session!)),
            tooltip: 'Enable All',
          ),
          IconButton(
            icon: const Icon(Icons.block, color: Colors.orange),
            onPressed: () => _confirmBulk(context, 'Disable All',
                () => ctrl.disableAllBindingEntries(
                    Provider.of<DashboardController>(context, listen: false).repository!,
                    Provider.of<DashboardController>(context, listen: false).session!)),
            tooltip: 'Disable All',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () => _confirmBulk(context, 'Delete All',
                () => ctrl.deleteAllBindingEntries(
                    Provider.of<DashboardController>(context, listen: false).repository!,
                    Provider.of<DashboardController>(context, listen: false).session!)),
            tooltip: 'Delete All',
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _showAddEditDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Binding'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: Size.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    if (ctrl.bindingEntries.isEmpty) {
      return Center(child: Text('No binding entries configured.', style: TextStyle(color: AppColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: ctrl.bindingEntries.length,
      itemBuilder: (_, i) {
        final entry = ctrl.bindingEntries[i];
        return Card(
          color: AppColors.surfaceCard,
          child: ListTile(
            title: Text(entry.mac, style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
            subtitle: Text('${entry.ip}  •  ${entry.statusLabel}',
                style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.toggle_on,
                    color: entry.enabled ? Colors.green : AppColors.textSecondary,
                    size: 24,
                  ),
                  onPressed: () {
                    final dash = Provider.of<DashboardController>(context, listen: false);
                    ctrl.toggleBindingEntry(dash.repository!, dash.session!, id: entry.id, enabled: !entry.enabled);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () {
                    final dash = Provider.of<DashboardController>(context, listen: false);
                    ctrl.deleteBindingEntry(dash.repository!, dash.session!, entry.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmBulk(BuildContext context, String action, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(action, style: TextStyle(color: AppColors.textPrimary)),
        content: Text('$action binding entries?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showAddEditDialog(BuildContext context) {
    final macCtrl = TextEditingController();
    final ipCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Add Binding Entry', style: TextStyle(color: AppColors.textPrimary)),
        content: SizedBox(
          // Limits the dialog width to a standard professional desktop/tablet size (e.g., 400-500)
          // or use your specific layout multiplier (e.g., 16 * 24)
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Field(label: 'MAC Address', controller: macCtrl),
                const SizedBox(height: 12),
                _Field(label: 'IP Address', controller: ipCtrl),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.saveBindingEntry(
                dash.repository!,
                dash.session!,
                BindingEntry(id: 0, mac: macCtrl.text, ip: ipCtrl.text),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _Field({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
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
