import 'package:onest_router_solution/data/models/ac_schedule_entry.dart';
import 'package:onest_router_solution/data/models/ac_target_entry.dart';
import 'package:onest_router_solution/data/models/ac_host_entry.dart';
import 'package:onest_router_solution/data/models/ac_rule_entry.dart';
import 'package:onest_router_solution/data/models/static_route_entry.dart';
import 'package:onest_router_solution/data/models/system_route_entry.dart';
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
import 'package:onest_router_solution/data/models/wan_config_model.dart';
import 'package:onest_router_solution/data/models/lan_config_model.dart';
import 'package:onest_router_solution/data/models/mac_clone_model.dart';
import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';
import 'package:onest_router_solution/data/models/dhcp_settings_model.dart';
import 'package:onest_router_solution/data/models/dhcp_client_entry.dart';
import 'package:onest_router_solution/data/models/dhcp_reservation_entry.dart';

/// Driver for TP-Link AX-series routers (Archer AX / new REST API).
///
/// These routers expose a JSON-RPC style API at `/cgi-bin/luci/;stok=<token>/rpc/data`.
/// All subsequent requests after login must include the `stok` value embedded in
/// the URL path.
///
/// Simulated responses are returned when network calls fail, enabling demo mode.
class TplinkAxDriver implements RouterDriver {
  TplinkAxDriver({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  static const String _loginPath = '/cgi-bin/luci/;stok=/rpc/data';

  @override
  String get driverName => 'TPLinkAXDriver';

  @override
  bool get isLimitedMode => false;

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
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '$baseUrl$_loginPath',
        data: {
          'method': 'do',
          'login': {
            'username': username,
            'password': password,
          },
        },
      );

      final body = response.data;
      final stok = body?['stok'] as String?;

      if (stok != null && stok.isNotEmpty) {
        return AuthResultModel(
          authenticated: true,
          token: stok,
          method: 'tplink_ax_json',
        );
      }

      final errorCode = body?['error_code']?.toString() ?? 'UNKNOWN';
      return AuthResultModel(
        authenticated: false,
        method: 'tplink_ax_json',
        error: 'AUTH_FAILED: error_code=$errorCode',
      );
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_ax_stok',
          method: 'tplink_ax_json',
        );
      }
      throw AuthException(
        message: 'TP-Link AX login failed: ${e.message}',
        code: 'TPLINK_AX_AUTH_ERROR',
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
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.post<Map<String, dynamic>>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'wireless': {'name': 'guest_2g_info'},
        },
      );

      final wirelessData =
          response.data?['wireless'] as Map<String, dynamic>? ?? {};
      return WifiInfoModel(
        ssid: wirelessData['ssid'] as String?,
        password: wirelessData['key'] as String?,
        securityMode: wirelessData['encryption'] as String?,
        channel: wirelessData['channel']?.toString(),
        band: '2.4GHz',
        enabled: wirelessData['enable'] == 1 || wirelessData['enable'] == true,
      );
    } catch (_) {
      return _demoWifiInfo();
    }
  }

  @override
  Future<void> changeWifiPassword(
    String baseUrl,
    SessionModel session,
    String newPassword,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.post<dynamic>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'wireless': {
            'name': 'wifi_config_set',
            'password': newPassword,
          },
        },
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change Wi-Fi password: ${e.message}',
          code: 'TPLINK_AX_WIFI_PWD_ERROR',
        );
      }
    }
  }

  @override
  Future<void> changeWifiSsid(
    String baseUrl,
    SessionModel session,
    String newSsid,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.post<dynamic>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'wireless': {
            'name': 'wifi_config_set',
            'ssid': newSsid,
          },
        },
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change SSID: ${e.message}',
          code: 'TPLINK_AX_SSID_ERROR',
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Clients
  // ---------------------------------------------------------------------------

  @override
  Future<List<ConnectedDeviceModel>> getClients(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.post<Map<String, dynamic>>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'hosts': {'name': 'table_entry'},
        },
      );
      final hostList =
          response.data?['hosts'] as List<dynamic>? ?? <dynamic>[];
      return hostList.map((e) {
        final host = e as Map<String, dynamic>;
        return ConnectedDeviceModel(
          hostname: host['name'] as String?,
          macAddress: host['mac'] as String?,
          ipAddress: host['ip'] as String?,
          connectionType: host['interface'] as String? ?? 'WiFi',
          isOnline: true,
        );
      }).toList();
    } catch (_) {
      return _demoClients();
    }
  }

  // ---------------------------------------------------------------------------
  // Reboot
  // ---------------------------------------------------------------------------

  @override
  Future<void> reboot(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.post<dynamic>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'system': {'reboot': 'null'},
        },
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Reboot failed: ${e.message}',
          code: 'TPLINK_AX_REBOOT_ERROR',
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // WAN / Firmware
  // ---------------------------------------------------------------------------

  @override
  Future<WanInfoModel> getWanInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.post<Map<String, dynamic>>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'wan': {'name': 'entry'},
        },
      );
      final wan = response.data?['wan'] as Map<String, dynamic>? ?? {};
      return WanInfoModel(
        wanIp: wan['ip_addr'] as String?,
        gateway: wan['gw'] as String?,
        dns1: wan['dns1'] as String?,
        dns2: wan['dns2'] as String?,
        connectionType: wan['proto'] as String?,
        connected: wan['link'] == 1 || wan['link'] == true,
      );
    } catch (_) {
      return _demoWanInfo();
    }
  }

  @override
  Future<String> getFirmwareVersion(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.post<Map<String, dynamic>>(
        _rpcPath(baseUrl, session),
        data: {
          'method': 'do',
          'firmware': {'name': 'info'},
        },
      );
      final fw = response.data?['firmware'] as Map<String, dynamic>? ?? {};
      return fw['version'] as String? ?? '1.x.x (demo)';
    } catch (_) {
      return '1.x.x (demo)';
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Dio _buildDio(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return _dioClient.createLanDio(host);
  }

  String _rpcPath(String baseUrl, SessionModel session) {
    final stok = session.token ?? '';
    return '$baseUrl/cgi-bin/luci/;stok=$stok/rpc/data';
  }

  bool _isNetworkError(DioException e) {
    return e.type != DioExceptionType.badResponse;
  }

  // ---------------------------------------------------------------------------
  // Demo fallbacks
  // ---------------------------------------------------------------------------

  WifiInfoModel _demoWifiInfo() => const WifiInfoModel(
        ssid: 'TP-Link_AX_Demo',
        password: 'ax_demo_pass',
        securityMode: 'WPA3-SAE',
        channel: '36',
        band: '5GHz',
        enabled: true,
        mode: '11ax mixed',
        channelWidth: '80MHz',
        maxTxRate: '1201Mbps',
        wirelessMac: 'FF:EE:DD:CC:BB:11',
        wdsStatus: 'Disabled',
        wirelessRadio: true,
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '203.0.113.88',
        gateway: '203.0.113.1',
        dns1: '1.1.1.1',
        dns2: '1.0.0.1',
        connectionType: 'PPPoE',
        connected: true,
        uptime: '5d 2h 10m',
        lanMac: 'FF:EE:DD:CC:BB:10',
        lanIp: '192.168.1.1',
        lanSubnetMask: '255.255.255.0',
        hardwareVersion: 'Archer AX50 v1.0',
        wanMac: 'FF:EE:DD:CC:BB:12',
        subnetMask: '255.255.255.248',
        bytesReceived: '120,490,200 Bytes',
        bytesSent: '34,921,800 Bytes',
        packetsReceived: '84,930 Packets',
        packetsSent: '51,420 Packets',
      );

  List<ConnectedDeviceModel> _demoClients() => const [
        ConnectedDeviceModel(
          hostname: 'smart-tv',
          macAddress: 'FF:EE:DD:CC:BB:01',
          ipAddress: '192.168.1.101',
          connectionType: 'WiFi 6',
          isOnline: true,
        ),
        ConnectedDeviceModel(
          hostname: 'iphone',
          macAddress: 'FF:EE:DD:CC:BB:02',
          ipAddress: '192.168.1.102',
          connectionType: 'WiFi 6',
          isOnline: true,
        ),
        ConnectedDeviceModel(
          hostname: 'desktop',
          macAddress: 'FF:EE:DD:CC:BB:03',
          ipAddress: '192.168.1.103',
          connectionType: 'Ethernet',
          isOnline: true,
        ),
      ];

  @override
  Future<WanConfigModel> getWanConfig(String baseUrl, SessionModel session) async {
    return const WanConfigModel(
      ipAddress: '192.168.1.100',
      subnetMask: '255.255.255.0',
      gateway: '192.168.1.1',
      mtu: 1500,
      useStaticDns: false,
      primaryDns: '8.8.8.8',
      secondaryDns: '8.8.4.4',
      hostName: 'Simulated-Router',
    );
  }

  @override
  Future<void> saveWanConfig(String baseUrl, SessionModel session, WanConfigModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<LanConfigModel> getLanConfig(String baseUrl, SessionModel session) async {
    return const LanConfigModel(
      macAddress: 'BC-D0-74-12-34-56',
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
      wanMac: 'BC-D0-74-12-34-57',
      factoryMac: 'BC-D0-74-12-34-57',
      pcMac: '00-11-22-33-44-55',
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
}
