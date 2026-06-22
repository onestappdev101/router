import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/dhcp_client_entry.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/dhcp_client_list_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class DhcpClientListScreen extends StatefulWidget {
  const DhcpClientListScreen({super.key});

  @override
  State<DhcpClientListScreen> createState() => _DhcpClientListScreenState();
}

class _DhcpClientListScreenState extends State<DhcpClientListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<DhcpClientListController>().fetchClients(dash.repository!, dash.session!);
    }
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
        title: Text('DHCP Client List', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          Consumer<DhcpClientListController>(
            builder: (_, ctrl, __) => IconButton(
              icon: ctrl.state == AppState.loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                  : const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
              onPressed: ctrl.state == AppState.loading ? null : _load,
              tooltip: 'Refresh',
            ),
          ),
        ],
      ),
      body: Consumer<DhcpClientListController>(
        builder: (_, ctrl, __) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();
          if (ctrl.error != null && ctrl.clients.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                  const SizedBox(height: 16),
                  Text('Failed to load client list', style: AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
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
          if (ctrl.clients.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.devices_other_rounded, color: AppColors.textSecondary, size: 64),
                  const SizedBox(height: 16),
                  Text('No DHCP clients found', style: AppTextStyle.heading3.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('Devices will appear here once they connect.', style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DashboardCardShell(
                title: 'Active Leases',
                icon: Icons.devices_rounded,
                iconColor: AppColors.primary,
                child: Text(
                  '${ctrl.clients.length} device${ctrl.clients.length == 1 ? '' : 's'} assigned by DHCP',
                  style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              ...ctrl.clients.map((c) => _buildClientCard(c)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildClientCard(DhcpClientEntry client) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.computer_rounded, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(client.hostname, style: AppTextStyle.label.copyWith(color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(client.ipAddress, style: AppTextStyle.caption.copyWith(color: AppColors.primary, fontFamily: 'monospace')),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.online.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.online, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text('Active', style: AppTextStyle.overline.copyWith(color: AppColors.online)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(Icons.memory_rounded, 'MAC', client.macAddress),
              const SizedBox(width: 16),
              _infoChip(Icons.timer_outlined, 'Expires', client.leaseExpires),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyle.overline.copyWith(color: AppColors.textSecondary)),
                Text(value, style: AppTextStyle.caption.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace'), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
