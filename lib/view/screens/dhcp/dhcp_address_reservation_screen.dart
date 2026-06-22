import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/dhcp_reservation_entry.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/dhcp_reservation_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class DhcpAddressReservationScreen extends StatefulWidget {
  const DhcpAddressReservationScreen({super.key});

  @override
  State<DhcpAddressReservationScreen> createState() => _DhcpAddressReservationScreenState();
}

class _DhcpAddressReservationScreenState extends State<DhcpAddressReservationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<DhcpReservationController>().fetchReservations(dash.repository!, dash.session!);
    }
  }

  void _showAddDialog() {
    final macCtrl = TextEditingController();
    final ipCtrl = TextEditingController();
    bool enabled = true;
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Add Reservation', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: macCtrl,
                  style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace'),
                  decoration: _deco('MAC Address', 'AA-BB-CC-DD-EE-FF', Icons.memory_rounded),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: ipCtrl,
                  style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace'),
                  decoration: _deco('Reserved IP', '192.168.0.50', Icons.lan_rounded),
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Enable', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary)),
                    Switch(
                      value: enabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      onChanged: (v) => setDialogState(() => enabled = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final entry = DhcpReservationEntry(
                  macAddress: macCtrl.text.trim(),
                  ipAddress: ipCtrl.text.trim(),
                  enabled: enabled,
                );
                Navigator.pop(ctx);
                final dash = Provider.of<DashboardController>(context, listen: false);
                if (dash.repository == null || dash.session == null) return;
                final ok = await context.read<DhcpReservationController>().addReservation(dash.repository!, dash.session!, entry);
                if (!mounted) return;
                final ctrl = context.read<DhcpReservationController>();
                _snack(ok ? (ctrl.successMessage ?? 'Added') : (ctrl.error ?? 'Failed'), ok);
                ctrl.clearMessages();
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text('Add', style: AppTextStyle.label.copyWith(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String macAddress) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Reservation', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        content: Text('Remove reservation for $macAddress?', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTextStyle.label.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final dash = Provider.of<DashboardController>(context, listen: false);
              if (dash.repository == null || dash.session == null) return;
              final ok = await context.read<DhcpReservationController>().deleteReservation(dash.repository!, dash.session!, macAddress);
              if (!mounted) return;
              final ctrl = context.read<DhcpReservationController>();
              _snack(ok ? (ctrl.successMessage ?? 'Deleted') : (ctrl.error ?? 'Failed'), ok);
              ctrl.clearMessages();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text('Delete', style: AppTextStyle.label.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _snack(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: success ? AppColors.online : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
  }

  InputDecoration _deco(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
      hintStyle: AppTextStyle.caption.copyWith(color: AppColors.textSecondary.withValues(alpha: 0.5)),
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 18),
      filled: true,
      fillColor: AppColors.surfaceCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Address Reservation', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
            tooltip: 'Add Reservation',
            onPressed: _showAddDialog,
          ),
        ],
      ),
      body: Consumer<DhcpReservationController>(
        builder: (_, ctrl, __) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();
          if (ctrl.reservations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border_rounded, color: AppColors.textSecondary, size: 64),
                  const SizedBox(height: 16),
                  Text('No Reservations', style: AppTextStyle.heading3.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('Tap + to assign a static IP to a device.', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _showAddDialog,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Reservation'),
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
                title: 'Static Reservations',
                icon: Icons.bookmark_rounded,
                iconColor: AppColors.primary,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${ctrl.reservations.length} entr${ctrl.reservations.length == 1 ? 'y' : 'ies'} configured',
                      style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    TextButton.icon(
                      onPressed: _showAddDialog,
                      icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                      label: Text('Add', style: AppTextStyle.caption.copyWith(color: AppColors.primary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...ctrl.reservations.map((r) => _buildReservationCard(r)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReservationCard(DhcpReservationEntry entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: entry.enabled ? AppColors.primary.withValues(alpha: 0.15) : AppColors.textSecondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.bookmark_rounded, color: entry.enabled ? AppColors.primary : AppColors.textSecondary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.ipAddress, style: AppTextStyle.label.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace')),
                const SizedBox(height: 2),
                Text(entry.macAddress, style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary, fontFamily: 'monospace')),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: entry.enabled ? AppColors.online.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(entry.enabled ? 'Enabled' : 'Disabled',
                style: AppTextStyle.overline.copyWith(color: entry.enabled ? AppColors.online : AppColors.error)),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
            onPressed: () => _confirmDelete(entry.macAddress),
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }
}
