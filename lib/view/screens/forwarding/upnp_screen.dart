import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_state.dart';
import '../../../core/constants/app_text_style.dart';
import '../../../data/models/upnp_model.dart';
import '../../../provider/controllers/dashboard_controller.dart';
import '../../../provider/controllers/upnp_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../home/widgets/card_shell.dart';

class UpnpScreen extends StatefulWidget {
  const UpnpScreen({super.key});

  @override
  State<UpnpScreen> createState() => _UpnpScreenState();
}

class _UpnpScreenState extends State<UpnpScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository != null && dash.session != null) {
      context.read<UpnpController>().fetchConfig(dash.repository!, dash.session!);
    }
  }

  Future<void> _toggleStatus(bool enabled) async {
    final dash = Provider.of<DashboardController>(context, listen: false);
    if (dash.repository == null || dash.session == null) return;

    final ok = await context.read<UpnpController>().setEnabled(dash.repository!, dash.session!, enabled);
    if (!mounted) return;
    final ctrl = context.read<UpnpController>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? (ctrl.successMessage ?? 'Status updated') : (ctrl.error ?? 'Toggle failed')),
      backgroundColor: ok ? AppColors.online : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
    ctrl.clearMessages();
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
        title: Text('UPnP Settings', style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: _load,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<UpnpController>(
        builder: (_, ctrl, __) {
          if (ctrl.state == AppState.loading) return const AppLoadingWidget();
          final config = ctrl.config ?? UpnpModel.defaults();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DashboardCardShell(
                title: 'Universal Plug and Play (UPnP)',
                icon: Icons.sync_rounded,
                iconColor: AppColors.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Allows devices on your network to automatically open firewall ports for applications (like online games or peer-to-peer networks) as needed.',
                      style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    Divider(height: 24, color: AppColors.border),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('UPnP Status', style: AppTextStyle.label.copyWith(color: AppColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text(
                              config.enabled ? 'Active / Enabled' : 'Disabled',
                              style: AppTextStyle.caption.copyWith(
                                color: config.enabled ? AppColors.online : AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Switch(
                          value: config.enabled,
                          activeColor: AppColors.primary,
                          onChanged: _toggleStatus,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Active UPnP Port Mappings',
                style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              if (config.portMappings.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.cloud_done_outlined, size: 40, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'No active port mappings',
                        style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Port mappings will appear here when applications open them dynamically.',
                        textAlign: TextAlign.center,
                        style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              else
                ...config.portMappings.map((e) => _buildPortCard(e)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPortCard(UpnpPortEntry mapping) {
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.settings_ethernet_rounded, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mapping.description,
                      style: AppTextStyle.label.copyWith(color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Client IP: ${mapping.ipAddress}',
                      style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.online.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  mapping.status,
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.online,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 24, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EXTERNAL PORT', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(mapping.externalPort, style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace')),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('INTERNAL PORT', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(mapping.internalPort, style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textPrimary, fontFamily: 'monospace')),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PROTOCOL', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(mapping.protocol, style: AppTextStyle.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
