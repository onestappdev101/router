import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/auth_result_model.dart';
import '../../data/models/discovery_result_model.dart';
import '../../data/models/fingerprint_result_model.dart';
import '../services/network_scanner_service.dart';
import '../services/fingerprint_service.dart';
import '../drivers/driver_registry.dart';

class RouterBrand {
  final String name;
  final IconData icon;
  final Color color;

  const RouterBrand({required this.name, required this.icon, required this.color});
}

class FirmwareOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const FirmwareOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class SetupStage {
  final String label;
  final IconData icon;

  const SetupStage({required this.label, required this.icon});
}

class SetupRepository {
  List<RouterBrand> getBrands() {
    return const [
      RouterBrand(name: 'TP-Link', icon: Icons.router, color: Color(0xFF1A73E8)),
      RouterBrand(name: 'Huawei', icon: Icons.router, color: Color(0xFFE53935)),
      RouterBrand(name: 'ASUS', icon: Icons.router, color: Color(0xFF00897B)),
      RouterBrand(name: 'OpenWrt', icon: Icons.terminal, color: Color(0xFFE65100)),
      RouterBrand(name: 'MikroTik', icon: Icons.router, color: Color(0xFF6A1B9A)),
      RouterBrand(name: 'Netgear', icon: Icons.router, color: Color(0xFF0277BD)),
      RouterBrand(name: 'D-Link', icon: Icons.router, color: Color(0xFF2E7D32)),
      RouterBrand(name: 'Tenda', icon: Icons.router, color: Color(0xFFF57F17)),
      RouterBrand(name: 'Linksys', icon: Icons.router, color: Color(0xFF4527A0)),
      RouterBrand(name: 'Other', icon: Icons.devices_other, color: Color(0xFF546E7A)),
    ];
  }

  List<FirmwareOption> getFirmwareOptions() {
    return const [
      FirmwareOption(
        title: 'Stock Firmware',
        subtitle: 'Original firmware provided by the manufacturer',
        icon: Icons.verified_outlined,
      ),
      FirmwareOption(
        title: 'Custom Firmware',
        subtitle: 'Third-party firmware like OpenWrt, DD-WRT, etc.',
        icon: Icons.tune,
      ),
    ];
  }

  List<String> getCustomFirmwareList() {
    return [
      'OpenWrt',
      'DD-WRT',
      'FreshTomato',
      'Gargoyle',
      'OpenWISP',
      'pfSense',
      'OPNsense',
      'VyOS',
      'IPFire',
      'Smoothwall',
    ];
  }

  List<SetupStage> getStages() {
    return const [
      SetupStage(label: 'Brand', icon: Icons.router_outlined),
      SetupStage(label: 'Firmware', icon: Icons.settings_outlined),
      SetupStage(label: 'Scan', icon: Icons.wifi_find_outlined),
      SetupStage(label: 'Identify', icon: Icons.fingerprint),
      SetupStage(label: 'Driver', icon: Icons.memory_outlined),
      SetupStage(label: 'Login', icon: Icons.login_outlined),
    ];
  }

  /// Phase 1+2 — Network Discovery & Router Detection.
  Future<DiscoveryResultModel> discoverRouter() async {
    final scanner = NetworkScannerService();
    return await scanner.discoverRouter();
  }

  /// Phase 3 — Router Fingerprinting.
  Future<FingerprintResultModel> fingerprintRouter(String baseUrl) async {
    final service = FingerprintService();
    return await service.fingerprint(baseUrl);
  }

  /// Phase 5 — Authentication.
  Future<AuthResultModel> connectToRouter(
    String username,
    String password, {
    required String baseUrl,
    required String driverName,
  }) async {
    // Map driverName back to FingerprintResultModel for selection
    final normalizedBrand = driverName
        .replaceAll('Driver', '')
        .replaceAll('TPLinkOld', 'tp-link')
        .replaceAll('TPLinkAX', 'tp-link')
        .toLowerCase();

    final fingerprint = FingerprintResultModel(
      brand: normalizedBrand,
      model: null,
      firmware: null,
      confidence: AppConstants.confidenceHigh,
      isAxSeries: driverName == AppConstants.driverTPLinkAX,
    );

    final driver = DriverRegistry.select(fingerprint);
    return await driver.login(baseUrl, username, password);
  }
}
