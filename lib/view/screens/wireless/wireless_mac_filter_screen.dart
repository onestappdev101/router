import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/wireless_mac_filter_controller.dart';
import '../../../data/models/wireless_mac_filter_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/app_error_widget.dart';
import '../home/widgets/card_shell.dart';

class WirelessMacFilterScreen extends StatefulWidget {
  const WirelessMacFilterScreen({super.key});

  @override
  State<WirelessMacFilterScreen> createState() => _WirelessMacFilterScreenState();
}

class _WirelessMacFilterScreenState extends State<WirelessMacFilterScreen> {
  final _addFormKey = GlobalKey<FormState>();
  late TextEditingController _macController;
  late TextEditingController _descController;
  bool _newEntryEnabled = true;

  @override
  void initState() {
    super.initState();
    _macController = TextEditingController();
    _descController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    if (dashboardCtrl.repository != null && dashboardCtrl.session != null) {
      context.read<WirelessMacFilterController>().fetchConfig(
            dashboardCtrl.repository!,
            dashboardCtrl.session!,
          );
    }
  }

  @override
  void dispose() {
    _macController.dispose();
    _descController.dispose();
    super.dispose();
  }

  bool _isValidMac(String value) {
    final regex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
    return regex.hasMatch(value);
  }

  void _toggleGlobalFilter(bool val) async {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final filterCtrl = Provider.of<WirelessMacFilterController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final ruleIndex = filterCtrl.config?.ruleIndex ?? 1;
    final success = await filterCtrl.saveRule(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      val,
      ruleIndex,
    );

    if (mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(filterCtrl.error ?? 'Failed to update MAC filtering state'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _updateRule(int? value) async {
    if (value == null) return;
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final filterCtrl = Provider.of<WirelessMacFilterController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final enabled = filterCtrl.config?.enabled ?? false;
    final success = await filterCtrl.saveRule(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      enabled,
      value,
    );

    if (mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(filterCtrl.error ?? 'Failed to update filtering rule'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showAddEntryDialog() {
    _macController.clear();
    _descController.clear();
    _newEntryEnabled = true;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: const Text('Add MAC Filter Entry', style: TextStyle(color: AppColors.textPrimary)),
              content: Form(
                key: _addFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('MAC Address', style: AppTextStyle.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _macController,
                        style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'XX-XX-XX-XX-XX-XX',
                          hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                          fillColor: AppColors.surfaceElevated,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'MAC address is required';
                          }
                          if (!_isValidMac(val.trim())) {
                            return 'Use XX-XX-XX-XX-XX-XX (dashes)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text('Description', style: AppTextStyle.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descController,
                        style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'e.g. My Phone',
                          hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
                          fillColor: AppColors.surfaceElevated,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Description is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Status (Enabled)', style: AppTextStyle.label),
                          Switch(
                            value: _newEntryEnabled,
                            activeColor: AppColors.primary,
                            onChanged: (val) {
                              setStateDialog(() {
                                _newEntryEnabled = val;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text('Add', style: TextStyle(color: AppColors.primary)),
                  onPressed: () {
                    if (_addFormKey.currentState!.validate()) {
                      Navigator.of(context).pop();
                      _addFilterEntry();
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _addFilterEntry() async {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final filterCtrl = Provider.of<WirelessMacFilterController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final entry = MacFilterEntry(
      macAddress: _macController.text.trim().toUpperCase(),
      description: _descController.text.trim(),
      enabled: _newEntryEnabled,
    );

    final success = await filterCtrl.addEntry(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      entry,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Filter entry added successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(filterCtrl.error ?? 'Failed to add entry'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _confirmDeleteEntry(String mac) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Delete Filter Entry', style: TextStyle(color: AppColors.textPrimary)),
          content: Text(
            'Are you sure you want to delete the entry for MAC: $mac?',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: AppColors.error)),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteFilterEntry(mac);
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteFilterEntry(String mac) async {
    final dashboardCtrl = Provider.of<DashboardController>(context, listen: false);
    final filterCtrl = Provider.of<WirelessMacFilterController>(context, listen: false);
    if (dashboardCtrl.repository == null || dashboardCtrl.session == null) return;

    final success = await filterCtrl.deleteEntry(
      dashboardCtrl.repository!,
      dashboardCtrl.session!,
      mac,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Filter entry deleted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(filterCtrl.error ?? 'Failed to delete entry'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Wireless MAC Filtering'),
      ),
      body: Consumer<WirelessMacFilterController>(
        builder: (context, ctrl, _) {
          if (ctrl.state == AppState.loading) {
            return const Center(child: AppLoadingWidget(message: 'Loading MAC filtering...'));
          }

          if (ctrl.state == AppState.error) {
            return Center(
              child: AppErrorWidget(
                message: ctrl.error ?? 'Error loading settings',
                onRetry: _loadData,
              ),
            );
          }

          final config = ctrl.config;
          if (config == null) {
            return const Center(child: Text('No MAC filtering config available.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Global Toggle Card
                DashboardCardShell(
                  title: 'MAC Filtering Status',
                  icon: Icons.filter_alt_rounded,
                  iconColor: AppColors.primary,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            config.enabled ? 'Enabled' : 'Disabled',
                            style: AppTextStyle.heading3.copyWith(
                              color: config.enabled ? AppColors.online : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Control station access to Wi-Fi',
                            style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Switch(
                        value: config.enabled,
                        activeColor: AppColors.primary,
                        onChanged: _toggleGlobalFilter,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Rule Configuration Card
                DashboardCardShell(
                  title: 'Filtering Rules',
                  icon: Icons.rule_rounded,
                  iconColor: AppColors.secondary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RadioListTile<int>(
                        value: 0,
                        groupValue: config.ruleIndex,
                        activeColor: AppColors.primary,
                        title: const Text(
                          'Allow access',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                        subtitle: const Text(
                          'Allow only stations specified by any enabled entries in the list to access the Internet.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                        onChanged: _updateRule,
                      ),
                      const Divider(color: AppColors.divider),
                      RadioListTile<int>(
                        value: 1,
                        groupValue: config.ruleIndex,
                        activeColor: AppColors.primary,
                        title: const Text(
                          'Deny access',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                        subtitle: const Text(
                          'Deny stations specified by any enabled entries in the list from accessing the Internet.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                        onChanged: _updateRule,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // List Card
                DashboardCardShell(
                  title: 'Filter Entries (${config.entries.length})',
                  icon: Icons.list_rounded,
                  iconColor: AppColors.accent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Manage Entries', style: AppTextStyle.label),
                          IconButton(
                            icon: const Icon(Icons.add_rounded, color: AppColors.primary),
                            onPressed: _showAddEntryDialog,
                          ),
                        ],
                      ),
                      const Divider(color: AppColors.divider),
                      if (config.entries.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              'No filtering entries added.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        )
                      else
                        Column(
                          children: List.generate(config.entries.length, (idx) {
                            final entry = config.entries[idx];
                            return Column(
                              children: [
                                if (idx > 0) const Divider(color: AppColors.divider),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    entry.description,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.macAddress,
                                        style: AppTextStyle.mono.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: entry.enabled
                                              ? AppColors.online.withOpacity(0.1)
                                              : AppColors.offline.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          entry.enabled ? 'Enabled' : 'Disabled',
                                          style: TextStyle(
                                            color: entry.enabled ? AppColors.online : AppColors.offline,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                                        onPressed: () => _confirmDeleteEntry(entry.macAddress),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }),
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
