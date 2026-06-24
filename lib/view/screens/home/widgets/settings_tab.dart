import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/theme_controller.dart';
import '../../../../provider/controllers/dashboard_controller.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Provider.of<ThemeController>(context);
    final dashCtrl = Provider.of<DashboardController>(context);
    final session = dashCtrl.session;
    final routerInfo = dashCtrl.routerInfo;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: AppTextStyle.heading1.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your application preferences and router session.',
              style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),

            // Appearance Section
            _buildSectionHeader('Appearance'),
            const SizedBox(height: 12),
            Card(
              color: AppColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.border, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: SwitchListTile(
                  title: Text(
                    'Dark Theme',
                    style: AppTextStyle.heading3.copyWith(color: AppColors.textPrimary, fontSize: 16),
                  ),
                  subtitle: Text(
                    'Toggle between dark and light themes',
                    style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  secondary: CircleAvatar(
                    backgroundColor: AppColors.surfaceElevated,
                    child: Icon(
                      themeCtrl.isDark ? Icons.dark_mode : Icons.light_mode,
                      color: AppColors.primary,
                    ),
                  ),
                  value: themeCtrl.isDark,
                  onChanged: (val) {
                    themeCtrl.toggleTheme();
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Router Session Section
            _buildSectionHeader('Router Session'),
            const SizedBox(height: 12),
            Card(
              color: AppColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.border, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (session != null) ...[
                      _buildInfoRow('Router IP', session.baseUrl),
                      const SizedBox(height: 12),
                      _buildInfoRow('Username', session.username),
                      const SizedBox(height: 12),
                      if (routerInfo != null) ...[
                        _buildInfoRow('Brand', routerInfo.brand?.toUpperCase() ?? 'Unknown'),
                        const SizedBox(height: 12),
                        _buildInfoRow('Model', routerInfo.model ?? 'Generic'),
                        const SizedBox(height: 12),
                        _buildInfoRow('Firmware', routerInfo.firmware ?? 'N/A'),
                        const SizedBox(height: 12),
                      ],
                    ],
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: AppColors.onError,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        _showLogoutConfirmDialog(context, dashCtrl);
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(
                        'Logout from Router',
                        style: AppTextStyle.button.copyWith(color: AppColors.onError),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyle.heading2.copyWith(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: AppTextStyle.heading3.copyWith(
            color: AppColors.textPrimary,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  void _showLogoutConfirmDialog(BuildContext context, DashboardController dashCtrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Confirm Logout',
            style: AppTextStyle.heading2.copyWith(color: AppColors.textPrimary),
          ),
          content: Text(
            'Are you sure you want to log out of the router? This will terminate your active session and return you to the setup screen.',
            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceElevated,
                foregroundColor: AppColors.textPrimary,
              ),
              child: Text(
                'Cancel',
                style: AppTextStyle.button.copyWith(color: AppColors.textPrimary),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onError,
              ),
              child: Text(
                'Logout',
                style: AppTextStyle.button.copyWith(color: AppColors.onError),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                dashCtrl.logout();
              },
            ),
          ],
        );
      },
    );
  }
}
