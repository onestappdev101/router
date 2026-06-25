import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'data/repositories/setup_repository.dart';
import 'data/repositories/onboarding_repository.dart';
import 'provider/controllers/home_controller.dart';
import 'provider/controllers/setup_controller.dart';
import 'provider/controllers/dashboard_controller.dart';
import 'provider/controllers/fallback_controller.dart';
import 'provider/controllers/onboarding_controller.dart';
import 'provider/controllers/wan_config_controller.dart';
import 'provider/controllers/lan_config_controller.dart';
import 'provider/controllers/mac_clone_controller.dart';
import 'package:onest_router_solution/provider/controllers/wireless_settings_controller.dart';
import 'package:onest_router_solution/provider/controllers/wireless_security_controller.dart';
import 'package:onest_router_solution/provider/controllers/wireless_mac_filter_controller.dart';
import 'package:onest_router_solution/provider/controllers/wireless_advanced_controller.dart';
import 'package:onest_router_solution/provider/controllers/wireless_statistics_controller.dart';
import 'package:onest_router_solution/provider/controllers/dhcp_settings_controller.dart';
import 'package:onest_router_solution/provider/controllers/dhcp_client_list_controller.dart';
import 'package:onest_router_solution/provider/controllers/dhcp_reservation_controller.dart';
import 'package:onest_router_solution/provider/controllers/virtual_servers_controller.dart';
import 'package:onest_router_solution/provider/controllers/port_triggering_controller.dart';
import 'package:onest_router_solution/provider/controllers/dmz_controller.dart';
import 'package:onest_router_solution/provider/controllers/upnp_controller.dart';
import 'package:onest_router_solution/provider/controllers/parental_control_controller.dart';
import 'package:onest_router_solution/provider/controllers/access_control_controller.dart';
import 'package:onest_router_solution/provider/controllers/advanced_routing_controller.dart';
import 'package:onest_router_solution/provider/controllers/bandwidth_controller.dart';
import 'package:onest_router_solution/provider/controllers/ip_mac_binding_controller.dart';
import 'package:onest_router_solution/provider/controllers/ddns_controller.dart';
import 'package:onest_router_solution/provider/controllers/settings_controller.dart';
import 'provider/controllers/theme_controller.dart';
import 'view/screens/welcome/welcome_screen.dart';
import 'view/screens/onboarding/onboarding_screen.dart';
import 'view/screens/setup/setup_screen.dart';
import 'view/screens/home/home_screen.dart';
import 'view/screens/fallback/fallback_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SetupController>(
          create: (_) => SetupController(SetupRepository()),
        ),
        ChangeNotifierProvider<HomeController>(
          create: (_) => HomeController(),
        ),
        ChangeNotifierProvider<DashboardController>(
          create: (_) => DashboardController(),
        ),
        ChangeNotifierProvider<FallbackController>(
          create: (_) => FallbackController(),
        ),
        ChangeNotifierProvider<OnboardingController>(
          create: (_) => OnboardingController(OnboardingRepository()),
        ),
        ChangeNotifierProvider<WanConfigController>(
          create: (_) => WanConfigController(),
        ),
        ChangeNotifierProvider<LanConfigController>(
          create: (_) => LanConfigController(),
        ),
        ChangeNotifierProvider<MacCloneController>(
          create: (_) => MacCloneController(),
        ),
        ChangeNotifierProvider<WirelessSettingsController>(
          create: (_) => WirelessSettingsController(),
        ),
        ChangeNotifierProvider<WirelessSecurityController>(
          create: (_) => WirelessSecurityController(),
        ),
        ChangeNotifierProvider<WirelessMacFilterController>(
          create: (_) => WirelessMacFilterController(),
        ),
        ChangeNotifierProvider<WirelessAdvancedController>(
          create: (_) => WirelessAdvancedController(),
        ),
        ChangeNotifierProvider<WirelessStatisticsController>(
          create: (_) => WirelessStatisticsController(),
        ),
        ChangeNotifierProvider<DhcpSettingsController>(
          create: (_) => DhcpSettingsController(),
        ),
        ChangeNotifierProvider<DhcpClientListController>(
          create: (_) => DhcpClientListController(),
        ),
        ChangeNotifierProvider<DhcpReservationController>(
          create: (_) => DhcpReservationController(),
        ),
        ChangeNotifierProvider<VirtualServersController>(
          create: (_) => VirtualServersController(),
        ),
        ChangeNotifierProvider<PortTriggeringController>(
          create: (_) => PortTriggeringController(),
        ),
        ChangeNotifierProvider<DmzController>(
          create: (_) => DmzController(),
        ),
        ChangeNotifierProvider<UpnpController>(
          create: (_) => UpnpController(),
        ),
        ChangeNotifierProvider<ParentalControlController>(
          create: (_) => ParentalControlController(),
        ),
        ChangeNotifierProvider<AccessControlController>(
          create: (_) => AccessControlController(),
        ),
        ChangeNotifierProvider<AdvancedRoutingController>(
          create: (_) => AdvancedRoutingController(),
        ),
        ChangeNotifierProvider<BandwidthController>(
          create: (_) => BandwidthController(),
        ),
        ChangeNotifierProvider<IpMacBindingController>(
          create: (_) => IpMacBindingController(),
        ),
        ChangeNotifierProvider<DdnsController>(
          create: (_) => DdnsController(),
        ),
        ChangeNotifierProvider<SettingsController>(
          create: (_) => SettingsController(),
        ),
        ChangeNotifierProvider<ThemeController>(
          create: (_) => ThemeController(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeController>(
      builder: (context, themeCtrl, _) {
        return MaterialApp(
          title: 'ONEST Router Solution',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: _AppRoot(),
        );
      },
    );
  }
}

class _AppRoot extends StatefulWidget {
  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _showWelcome = true;
  bool _showOnboarding = false;
  bool _showSetup = false;

  void _onGetStarted() {
    setState(() {
      _showWelcome = false;
      _showOnboarding = true;
    });
  }

  void _onOnboardingComplete() {
    setState(() {
      _showOnboarding = false;
      _showSetup = true;
    });
  }

  void _onSetupComplete() {
    final setupController = Provider.of<SetupController>(context, listen: false);
    final dashboardController = Provider.of<DashboardController>(context, listen: false);
    if (setupController.activeSession != null && setupController.routerInfo != null) {
      dashboardController.setActiveSession(
        setupController.activeSession!,
        setupController.routerInfo!,
      );
    }
    setState(() {
      _showSetup = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final setupController = Provider.of<SetupController>(context);
    final fallbackController = Provider.of<FallbackController>(context);
    final dashboardController = Provider.of<DashboardController>(context);

    // If the dashboard session is null and we are not showing any initialization screen,
    // it means the user has logged out. We reset our navigation and setup controller.
    if (dashboardController.session == null && !_showWelcome && !_showOnboarding && !_showSetup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setupController.resetSetup();
        setState(() {
          _showWelcome = true;
          _showOnboarding = false;
          _showSetup = false;
        });
      });
    }

    // Propagate errors from SetupController to FallbackController
    if (setupController.errorCode != null && !fallbackController.hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        fallbackController.setError(
          setupController.errorCode!,
          customMessage: setupController.errorMessage,
        );
      });
    }

    if (fallbackController.hasError) {
      return FallbackScreen(
        onResetSetup: () {
          setupController.resetSetup();
          fallbackController.clearError();
        },
      );
    }

    if (_showWelcome) {
      return WelcomeScreen(onGetStarted: _onGetStarted);
    }
    if (_showOnboarding) {
      return OnboardingScreen(onCompleted: _onOnboardingComplete);
    }
    if (_showSetup) {
      return SetupScreen(onCompleted: _onSetupComplete);
    }
    return const HomeScreen();
  }
}
