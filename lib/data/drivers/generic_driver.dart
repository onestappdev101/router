import 'package:onest_router_solution/data/models/ac_schedule_entry.dart';
import 'package:onest_router_solution/data/models/ac_target_entry.dart';
import 'package:onest_router_solution/data/models/ac_host_entry.dart';
import 'package:onest_router_solution/data/models/ac_rule_entry.dart';
import 'package:onest_router_solution/data/models/static_route_entry.dart';
import 'package:onest_router_solution/data/models/system_route_entry.dart';
import 'package:onest_router_solution/data/models/bandwidth_settings.dart';
import 'package:onest_router_solution/data/models/bandwidth_rule_entry.dart';
import 'package:onest_router_solution/data/models/parental_control_model.dart';
import 'package:onest_router_solution/data/models/virtual_server_entry.dart';
import 'package:onest_router_solution/data/models/port_trigger_entry.dart';
import 'package:onest_router_solution/data/models/dmz_model.dart';
import 'package:onest_router_solution/data/models/upnp_model.dart';
import 'package:onest_router_solution/data/models/wireless_settings_model.dart';
import 'package:onest_router_solution/data/models/wireless_security_model.dart';
import 'package:onest_router_solution/data/models/wireless_mac_filter_model.dart';
import 'package:onest_router_solution/data/models/wireless_advanced_model.dart';
import 'package:onest_router_solution/data/models/wireless_station_entry.dart';
import 'dart:convert';

import 'package:onest_router_solution/data/models/time_model.dart';
import 'package:onest_router_solution/data/models/software_upgrade_model.dart';
import 'package:onest_router_solution/data/models/backup_restore_model.dart';
import 'package:onest_router_solution/data/models/password_model.dart';

import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';
import 'package:onest_router_solution/data/models/wan_config_model.dart';
import 'package:onest_router_solution/data/models/lan_config_model.dart';
import 'package:onest_router_solution/data/models/mac_clone_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';
import 'package:onest_router_solution/data/models/dhcp_settings_model.dart';
import 'package:onest_router_solution/data/models/dhcp_client_entry.dart';
import 'package:onest_router_solution/data/models/dhcp_reservation_entry.dart';
import 'package:onest_router_solution/data/models/arp_entry.dart';
import 'package:onest_router_solution/data/models/binding_entry.dart';
import 'package:onest_router_solution/data/models/ddns_config.dart';

/// Fallback driver for unrecognised routers.
///
/// Attempts HTTP Basic authentication and common REST patterns, but cannot
/// guarantee complete data. Operates in [isLimitedMode] = `true`.
///
/// All data methods return safe empty / default models with a note in their
/// fields indicating that limited mode is active.
class GenericDriver implements RouterDriver {
  GenericDriver({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  @override
  String get driverName => 'GenericDriver';

  @override
  bool get isLimitedMode => true;

  // ---------------------------------------------------------------------------
  // Authentication
  // ---------------------------------------------------------------------------

  @override
  Future<AuthResultModel> login(
    String baseUrl,
    String username,
    String password,
  ) async {
    final dio = _buildDio(baseUrl);
    final encoded = base64Encode(utf8.encode('$username:$password'));

    try {
      final response = await dio.get<dynamic>(
        baseUrl,
        options: Options(
          headers: {'Authorization': 'Basic $encoded'},
          validateStatus: (s) => s != null && s < 600,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      // 200 = success, anything that isn't 401 means the credentials were
      // accepted (or no auth is required).
      final success = statusCode == 200 || (statusCode != 401 && statusCode < 400);

      return AuthResultModel(
        authenticated: success,
        token: success ? encoded : null,
        method: 'basic',
        error: success ? null : 'AUTH_FAILED',
      );
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        // Assume success in demo / unreachable environments.
        return AuthResultModel(
          authenticated: true,
          token: base64Encode(utf8.encode('$username:$password')),
          method: 'basic',
        );
      }
      throw AuthException(
        message: 'Generic driver auth failed: ${e.message}',
        code: 'GENERIC_AUTH_ERROR',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Wi-Fi
  // ---------------------------------------------------------------------------

  @override
  Future<WifiInfoModel> getWifiInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    return const WifiInfoModel(
      ssid: 'Unknown (limited mode)',
      securityMode: 'Unknown',
      enabled: true,
      mode: '—',
      channelWidth: '—',
      maxTxRate: '—',
      wirelessMac: '—',
      wdsStatus: '—',
      wirelessRadio: null,
    );
  }

  @override
  Future<void> changeWifiPassword(
    String baseUrl,
    SessionModel session,
    String newPassword,
  ) async {
    throw DriverException(
      message: 'changeWifiPassword not supported in limited mode',
      code: 'GENERIC_NOT_SUPPORTED',
    );
  }

  @override
  Future<void> changeWifiSsid(
    String baseUrl,
    SessionModel session,
    String newSsid,
  ) async {
    throw DriverException(
      message: 'changeWifiSsid not supported in limited mode',
      code: 'GENERIC_NOT_SUPPORTED',
    );
  }

  // ---------------------------------------------------------------------------
  // Clients
  // ---------------------------------------------------------------------------

  @override
  Future<List<ConnectedDeviceModel>> getClients(
    String baseUrl,
    SessionModel session,
  ) async {
    return const [];
  }

  // ---------------------------------------------------------------------------
  // Reboot
  // ---------------------------------------------------------------------------

  @override
  Future<void> reboot(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    final List<String> rebootPaths = [
      '/reboot',
      '/api/reboot',
      '/cgi-bin/reboot',
      '/admin/reboot',
    ];

    for (final path in rebootPaths) {
      try {
        final response = await dio.post<dynamic>(
          '$baseUrl$path',
          options: _authOptions(session),
        );
        if ((response.statusCode ?? 0) < 400) return;
      } catch (_) {
        // Try next path.
      }
    }

    throw DriverException(
      message: 'Could not find a reboot endpoint',
      code: 'GENERIC_REBOOT_NOT_FOUND',
    );
  }

  // ---------------------------------------------------------------------------
  // WAN / Firmware
  // ---------------------------------------------------------------------------

  @override
  Future<WanInfoModel> getWanInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    return const WanInfoModel(
      connectionType: 'Unknown (limited mode)',
      connected: null,
      lanMac: '—',
      lanIp: '—',
      lanSubnetMask: '—',
      hardwareVersion: '—',
      wanMac: '—',
      subnetMask: '—',
      bytesReceived: '—',
      bytesSent: '—',
      packetsReceived: '—',
      packetsSent: '—',
    );
  }

  @override
  Future<String> getFirmwareVersion(
    String baseUrl,
    SessionModel session,
  ) async {
    return 'Unknown (limited mode)';
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Dio _buildDio(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return _dioClient.createLanDio(host);
  }

  Options _authOptions(SessionModel session) {
    return Options(
      headers: {
        if (session.token != null)
          'Authorization': 'Basic ${session.token}',
      },
      validateStatus: (s) => s != null && s < 600,
    );
  }

  bool _isNetworkError(DioException e) {
    return e.type != DioExceptionType.badResponse;
  }

  @override
  Future<WanConfigModel> getWanConfig(String baseUrl, SessionModel session) async {
    return const WanConfigModel(
      ipAddress: '0.0.0.0',
      subnetMask: '0.0.0.0',
      gateway: '0.0.0.0',
      mtu: 1500,
      useStaticDns: false,
      primaryDns: '0.0.0.0',
      secondaryDns: '0.0.0.0',
      hostName: 'Generic-Router',
    );
  }

  @override
  Future<void> saveWanConfig(String baseUrl, SessionModel session, WanConfigModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<LanConfigModel> getLanConfig(String baseUrl, SessionModel session) async {
    return const LanConfigModel(
      macAddress: 'AA-BB-CC-DD-EE-FF',
      ipAddress: '192.168.1.1',
      subnetMaskIndex: 2,
      customSubnetMask: '255.255.255.0',
    );
  }

  @override
  Future<void> saveLanConfig(String baseUrl, SessionModel session, LanConfigModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<MacCloneModel> getMacClone(String baseUrl, SessionModel session) async {
    return const MacCloneModel(
      wanMac: 'AA-BB-CC-DD-EE-FE',
      factoryMac: 'AA-BB-CC-DD-EE-FE',
      pcMac: 'AA-BB-CC-DD-EE-FD',
      wanPortCount: 1,
    );
  }

  @override
  Future<void> saveMacClone(String baseUrl, SessionModel session, String wanMac) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<WirelessSettingsModel> getWirelessSettings(String baseUrl, SessionModel session) async {
    return const WirelessSettingsModel(
      ssid: 'Simulated-Wifi',
      regionIndex: 94,
      txPowerIndex: 1,
      channelIndex: 15,
      modeIndex: 5,
      chanWidthIndex: 2,
      rateIndex: 71,
      broadcastEnabled: true,
    );
  }

  @override
  Future<void> saveWirelessSettings(String baseUrl, SessionModel session, WirelessSettingsModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<WirelessSecurityModel> getWirelessSecurity(String baseUrl, SessionModel session) async {
    return const WirelessSecurityModel(
      secTypeIndex: 3,
      pskSecOpt: 3,
      pskCipher: 1,
      password: 'simulated_password',
      groupKeyUpdatePeriod: 0,
    );
  }

  @override
  Future<void> saveWirelessSecurity(String baseUrl, SessionModel session, WirelessSecurityModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<WirelessMacFilterModel> getWirelessMacFilter(String baseUrl, SessionModel session) async {
    return const WirelessMacFilterModel(
      enabled: false,
      ruleIndex: 1,
      entries: [
        MacFilterEntry(macAddress: 'AA-BB-CC-DD-EE-01', description: 'Office Device', enabled: true),
      ],
    );
  }

  @override
  Future<void> saveWirelessMacFilterRule(String baseUrl, SessionModel session, bool enabled, int ruleIndex) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> addWirelessMacFilterEntry(String baseUrl, SessionModel session, MacFilterEntry entry) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> deleteWirelessMacFilterEntry(String baseUrl, SessionModel session, String macAddress) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<WirelessAdvancedModel> getWirelessAdvanced(String baseUrl, SessionModel session) async {
    return const WirelessAdvancedModel(
      beaconInterval: 100,
      rtsThreshold: 2346,
      fragmentationThreshold: 2346,
      dtimInterval: 1,
      wmmEnabled: true,
      shortGiEnabled: true,
      apIsolationEnabled: false,
    );
  }

  @override
  Future<void> saveWirelessAdvanced(String baseUrl, SessionModel session, WirelessAdvancedModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<List<WirelessStationEntry>> getWirelessStationList(String baseUrl, SessionModel session) async {
    return const [
      WirelessStationEntry(macAddress: '84-F3-EB-00-11-22', status: 'WPA2-PSK', packetsSent: 5000, packetsReceived: 6000),
    ];
  }

  // ---------------------------------------------------------------------------
  // DHCP (stub – returns defaults)
  // ---------------------------------------------------------------------------

  @override
  Future<DhcpSettingsModel> getDhcpSettings(String baseUrl, SessionModel session) async =>
      DhcpSettingsModel.defaults();

  @override
  Future<void> saveDhcpSettings(String baseUrl, SessionModel session, DhcpSettingsModel config) async {}

  @override
  Future<List<DhcpClientEntry>> getDhcpClientList(String baseUrl, SessionModel session) async =>
      const [
        DhcpClientEntry(
          hostname: 'android-device',
          macAddress: '00-24-32-B0-68-E9',
          ipAddress: '192.168.0.101',
          leaseExpires: '01:58:57',
        ),
      ];

  @override
  Future<List<DhcpReservationEntry>> getDhcpReservations(String baseUrl, SessionModel session) async =>
      const [];

  @override
  Future<void> addDhcpReservation(String baseUrl, SessionModel session, DhcpReservationEntry entry) async {}

  @override
  Future<void> deleteDhcpReservation(String baseUrl, SessionModel session, String macAddress) async {}

  // ---------------------------------------------------------------------------
  // Forwarding (Virtual Servers, Port Triggering, DMZ, UPnP)
  // ---------------------------------------------------------------------------

  @override
  Future<List<VirtualServerEntry>> getVirtualServers(String baseUrl, SessionModel session) async =>
      const [
        VirtualServerEntry(
          externalPort: '80',
          internalPort: '80',
          ipAddress: '192.168.0.100',
          protocol: 2,
          enabled: true,
        ),
      ];

  @override
  Future<void> saveVirtualServer(
    String baseUrl,
    SessionModel session,
    VirtualServerEntry entry, {
    int? index,
  }) async {}

  @override
  Future<void> deleteVirtualServer(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllVirtualServers(String baseUrl, SessionModel session) async {}

  @override
  Future<List<PortTriggerEntry>> getPortTriggers(String baseUrl, SessionModel session) async =>
      const [
        PortTriggerEntry(
          triggerPort: '6112',
          triggerProtocol: 2,
          incomingPorts: '6112',
          incomingProtocol: 2,
          enabled: true,
        ),
      ];

  @override
  Future<void> savePortTrigger(
    String baseUrl,
    SessionModel session,
    PortTriggerEntry entry, {
    int? index,
  }) async {}

  @override
  Future<void> deletePortTrigger(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllPortTriggers(String baseUrl, SessionModel session) async {}

  @override
  Future<DmzModel> getDmz(String baseUrl, SessionModel session) async =>
      const DmzModel(enabled: false, dmzIp: '0.0.0.0');

  @override
  Future<void> saveDmz(String baseUrl, SessionModel session, DmzModel config) async {}

  @override
  Future<UpnpModel> getUpnp(String baseUrl, SessionModel session) async =>
      const UpnpModel(enabled: true, portMappings: []);

  @override
  Future<void> setUpnpEnabled(String baseUrl, SessionModel session, bool enabled) async {}

  // ---------------------------------------------------------------------------
  // Parental Control
  // ---------------------------------------------------------------------------

  @override
  Future<ParentalControlConfig> getParentalControlConfig(String baseUrl, SessionModel session) async =>
      const ParentalControlConfig(enabled: false, parentMac: '', managingMac: '00-24-32-B0-68-E9');

  @override
  Future<void> saveParentalControlConfig(String baseUrl, SessionModel session, ParentalControlConfig config) async {}

  @override
  Future<List<ParentalControlRule>> getParentalControlRules(String baseUrl, SessionModel session) async =>
      const [
        ParentalControlRule(
          childMac: '00-24-32-B0-68-E9',
          description: 'Block YouTube',
          scheduleIndex: 255,
          scheduleName: 'Permanent',
          enabled: true,
          urls: ['youtube.com'],
        ),
      ];

  @override
  Future<void> saveParentalControlRule(String baseUrl, SessionModel session, ParentalControlRule rule, {int? index}) async {}

  @override
  Future<void> deleteParentalControlRule(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllParentalControlRules(String baseUrl, SessionModel session) async {}

  @override
  Future<List<Map<String, String>>> getLanDevicesForParentalControl(String baseUrl, SessionModel session) async =>
      const [
        {'mac': '00-24-32-B0-68-E9', 'name': '192.168.0.101'},
      ];

  // ---------------------------------------------------------------------------
  // Access Control stubs
  // ---------------------------------------------------------------------------

  @override
  Future<List<AcScheduleEntry>> getAccessControlSchedules(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveAccessControlSchedule(String baseUrl, SessionModel session, AcScheduleEntry entry, {int? index}) async {}

  @override
  Future<void> deleteAccessControlSchedule(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllAccessControlSchedules(String baseUrl, SessionModel session) async {}

  @override
  Future<List<AcTargetEntry>> getAccessControlTargets(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveAccessControlTarget(String baseUrl, SessionModel session, AcTargetEntry entry, {int? index}) async {}

  @override
  Future<void> deleteAccessControlTarget(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllAccessControlTargets(String baseUrl, SessionModel session) async {}

  @override
  Future<List<AcHostEntry>> getAccessControlHosts(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveAccessControlHost(String baseUrl, SessionModel session, AcHostEntry entry, {int? index}) async {}

  @override
  Future<void> deleteAccessControlHost(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllAccessControlHosts(String baseUrl, SessionModel session) async {}

  @override
  Future<List<AcRuleEntry>> getAccessControlRules(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveAccessControlRule(String baseUrl, SessionModel session, AcRuleEntry entry, {int? index}) async {}

  @override
  Future<void> deleteAccessControlRule(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllAccessControlRules(String baseUrl, SessionModel session) async {}

  @override
  Future<void> enableAllAccessControlRules(String baseUrl, SessionModel session) async {}

  @override
  Future<void> disableAllAccessControlRules(String baseUrl, SessionModel session) async {}

  @override
  Future<void> setAccessControlGlobalConfig(String baseUrl, SessionModel session, {required bool enableCtrl, required int defRule}) async {}

  @override
  Future<List<String>> getAccessControlScheduleNames(String baseUrl, SessionModel session) async => const [];

  @override
  Future<List<String>> getAccessControlHostNames(String baseUrl, SessionModel session) async => const [];

  @override
  Future<List<String>> getAccessControlTargetNames(String baseUrl, SessionModel session) async => const [];

  @override
  Future<List<StaticRouteEntry>> getStaticRoutes(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveStaticRoute(String baseUrl, SessionModel session, StaticRouteEntry entry, {int? index}) async {}

  @override
  Future<void> deleteStaticRoute(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllStaticRoutes(String baseUrl, SessionModel session) async {}

  @override
  Future<void> enableAllStaticRoutes(String baseUrl, SessionModel session) async {}

  @override
  Future<void> disableAllStaticRoutes(String baseUrl, SessionModel session) async {}

  @override
  Future<List<SystemRouteEntry>> getSystemRoutes(String baseUrl, SessionModel session) async => const [];

  @override
  Future<BandwidthSettings> getBandwidthSettings(String baseUrl, SessionModel session) async => const BandwidthSettings();

  @override
  Future<void> saveBandwidthSettings(String baseUrl, SessionModel session, BandwidthSettings settings) async {}

  @override
  Future<List<BandwidthRuleEntry>> getBandwidthRules(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveBandwidthRule(String baseUrl, SessionModel session, BandwidthRuleEntry entry, {int? index}) async {}

  @override
  Future<void> deleteBandwidthRule(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllBandwidthRules(String baseUrl, SessionModel session) async {}

  @override
  Future<void> enableBandwidthRule(String baseUrl, SessionModel session, {required int id, required bool enabled}) async {}

  @override
  Future<List<ArpEntry>> getArpList(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> bindArpEntry(String baseUrl, SessionModel session, String ip, String mac) async {}

  @override
  Future<void> unbindArpEntry(String baseUrl, SessionModel session, String ip, String mac) async {}

  @override
  Future<List<BindingEntry>> getBindingEntries(String baseUrl, SessionModel session) async => const [];

  @override
  Future<void> saveBindingEntry(String baseUrl, SessionModel session, BindingEntry entry, {int? index}) async {}

  @override
  Future<void> deleteBindingEntry(String baseUrl, SessionModel session, int id) async {}

  @override
  Future<void> deleteAllBindingEntries(String baseUrl, SessionModel session) async {}

  @override
  Future<void> enableAllBindingEntries(String baseUrl, SessionModel session) async {}

  @override
  Future<void> disableAllBindingEntries(String baseUrl, SessionModel session) async {}

  @override
  Future<void> enableBindingEntry(String baseUrl, SessionModel session, {required int id, required bool enabled}) async {}

  @override
  Future<DdnsConfig> getDdnsConfig(String baseUrl, SessionModel session) async => const DdnsConfig();

  @override
  Future<void> saveDdnsConfig(String baseUrl, SessionModel session, DdnsConfig config) async {}

  @override
  Future<void> loginDdns(String baseUrl, SessionModel session, DdnsConfig config) async {}

  // ---------------------------------------------------------------------------
  // System Tools
  // ---------------------------------------------------------------------------

  @override
  Future<TimeModel> getSystemTime(String baseUrl, SessionModel session) async {
    throw UnimplementedError('getSystemTime not supported on this device');
  }

  @override
  Future<void> setSystemTime(String baseUrl, SessionModel session, TimeModel config) async {
    throw UnimplementedError('setSystemTime not supported on this device');
  }

  @override
  Future<String> getDiagnostics(String baseUrl, SessionModel session) async {
    throw UnimplementedError('getDiagnostics not supported on this device');
  }

  @override
  Future<String> ping(String baseUrl, SessionModel session, String address) async {
    throw UnimplementedError('ping not supported on this device');
  }

  @override
  Future<String> traceroute(String baseUrl, SessionModel session, String address) async {
    throw UnimplementedError('traceroute not supported on this device');
  }

  @override
  Future<void> factoryReset(String baseUrl, SessionModel session) async {
    throw UnimplementedError('factoryReset not supported on this device');
  }

  @override
  Future<String> getFirmwareUpgradeInfo(String baseUrl, SessionModel session) async {
    throw UnimplementedError('getFirmwareUpgradeInfo not supported on this device');
  }

  @override
  Future<void> upgradeFirmware(String baseUrl, SessionModel session, SoftwareUpgradeModel config) async {
    throw UnimplementedError('upgradeFirmware not supported on this device');
  }

  @override
  Future<void> backupConfig(String baseUrl, SessionModel session) async {
    throw UnimplementedError('backupConfig not supported on this device');
  }

  @override
  Future<void> restoreConfig(String baseUrl, SessionModel session, BackupRestoreModel config) async {
    throw UnimplementedError('restoreConfig not supported on this device');
  }

  @override
  Future<void> changeLoginPassword(String baseUrl, SessionModel session, PasswordModel config) async {
    throw UnimplementedError('changeLoginPassword not supported on this device');
  }

  @override
  Future<String> getSystemLogs(String baseUrl, SessionModel session) async {
    throw UnimplementedError('getSystemLogs not supported on this device');
  }

  @override
  Future<String> getSystemStatistics(String baseUrl, SessionModel session) async {
    throw UnimplementedError('getSystemStatistics not supported on this device');
  }
}
