import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/app_state.dart';
import '../../../data/models/static_route_entry.dart';
import '../../../provider/controllers/advanced_routing_controller.dart';
import '../../../provider/controllers/dashboard_controller.dart';

class AdvancedRoutingScreen extends StatefulWidget {
  const AdvancedRoutingScreen({super.key});

  @override
  State<AdvancedRoutingScreen> createState() => _AdvancedRoutingScreenState();
}

class _AdvancedRoutingScreenState extends State<AdvancedRoutingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<AdvancedRoutingController>().currentTabIndex = _tabController.index;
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
    final ctrl = context.read<AdvancedRoutingController>();
    ctrl.fetchStaticRoutes(dash.repository!, dash.session!);
    ctrl.fetchSystemRoutes(dash.repository!, dash.session!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'Advanced Routing',
          style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Routing List'),
            Tab(text: 'System Routing Table'),
          ],
        ),
      ),
      body: Consumer<AdvancedRoutingController>(
        builder: (_, ctrl, _) => TabBarView(
          controller: _tabController,
          children: [
            _StaticRoutesTab(ctrl: ctrl, onRefresh: _load),
            _SystemRoutesTab(ctrl: ctrl, onRefresh: _load),
          ],
        ),
      ),
    );
  }
}

class _StaticRoutesTab extends StatelessWidget {
  final AdvancedRoutingController ctrl;
  final VoidCallback onRefresh;

  const _StaticRoutesTab({required this.ctrl, required this.onRefresh});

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
            icon:  Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: onRefresh,
            tooltip: 'Refresh',
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.green),
            onPressed: () => _confirmBulkAction(context, 'Enable All', () {
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.enableAllStaticRoutes(dash.repository!, dash.session!);
            }),
            tooltip: 'Enable All',
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.block, color: Colors.orange),
            onPressed: () => _confirmBulkAction(context, 'Disable All', () {
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.disableAllStaticRoutes(dash.repository!, dash.session!);
            }),
            tooltip: 'Disable All',
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () => _confirmBulkAction(context, 'Delete All', () {
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.deleteAllStaticRoutes(dash.repository!, dash.session!);
            }),
            tooltip: 'Delete All',
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _showAddEditDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Route'),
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
    if (ctrl.staticRoutes.isEmpty) {
      return  Center(child: Text('No static routes configured.', style: TextStyle(color: AppColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: ctrl.staticRoutes.length,
      itemBuilder: (_, i) {
        final route = ctrl.staticRoutes[i];
        return Card(
          color: AppColors.surfaceCard,
          child: ListTile(
            title: Text('${route.ip} / ${route.mask}', style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
            subtitle: Text('Gateway: ${route.gateway}  •  ${route.statusLabel}', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon:  Icon(Icons.edit, color: AppColors.textSecondary, size: 20),
                  onPressed: () => _showAddEditDialog(context, entry: route, index: i),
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

  void _confirmBulkAction(BuildContext context, String action, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(action, style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Are you sure you want to $action?', style:  TextStyle(color: AppColors.textSecondary)),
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

  void _confirmDelete(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Route', style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Delete this static route?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final dash = Provider.of<DashboardController>(context, listen: false);
              ctrl.deleteStaticRoute(dash.repository!, dash.session!, index);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {StaticRouteEntry? entry, int? index}) {
    final ipCtrl = TextEditingController(text: entry?.ip ?? '');
    final maskCtrl = TextEditingController(text: entry?.mask ?? '');
    final gatewayCtrl = TextEditingController(text: entry?.gateway ?? '');
    bool enabled = entry?.enabled ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(entry == null ? 'Add Static Route' : 'Edit Static Route',
              style:  TextStyle(color: AppColors.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TextField(label: 'Destination IP', controller: ipCtrl),
                const SizedBox(height: 12),
                _TextField(label: 'Subnet Mask', controller: maskCtrl),
                const SizedBox(height: 12),
                _TextField(label: 'Gateway', controller: gatewayCtrl),
                const SizedBox(height: 12),
                SwitchListTile(
                  title:  Text('Enabled', style: TextStyle(color: AppColors.textPrimary)),
                  value: enabled,
                  onChanged: (v) => setDialogState(() => enabled = v),
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                final dash = Provider.of<DashboardController>(context, listen: false);
                ctrl.saveStaticRoute(
                  dash.repository!,
                  dash.session!,
                  StaticRouteEntry(ip: ipCtrl.text, mask: maskCtrl.text, gateway: gatewayCtrl.text, enabled: enabled),
                  index: index,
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

class _TextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _TextField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style:  TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:  TextStyle(color: AppColors.textSecondary),
        enabledBorder:  OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
        focusedBorder:  OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
      ),
    );
  }
}

class _SystemRoutesTab extends StatelessWidget {
  final AdvancedRoutingController ctrl;
  final VoidCallback onRefresh;

  const _SystemRoutesTab({required this.ctrl, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (ctrl.sysState == AppState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (ctrl.sysState == AppState.error) {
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon:  Icon(Icons.refresh, color: AppColors.textSecondary),
                onPressed: onRefresh,
                tooltip: 'Refresh',
              ),
              const Spacer(),
              Text('${ctrl.systemRoutes.length} route(s)',
                  style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        Expanded(
          child: ctrl.systemRoutes.isEmpty
              ?  Center(
                  child: Text('No system routes found.',
                      style: TextStyle(color: AppColors.textSecondary)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ctrl.systemRoutes.length,
                  itemBuilder: (_, i) {
                    final route = ctrl.systemRoutes[i];
                    return Card(
                      color: AppColors.surfaceCard,
                      child: ListTile(
                        title: Text(
                          '${route.destination} / ${route.netmask}',
                          style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
                        ),
                        subtitle: Text(
                          'Gateway: ${route.gateway}  •  Interface: ${route.interface_}',
                          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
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
