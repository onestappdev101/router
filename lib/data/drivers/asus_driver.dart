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
import 'dart:convert';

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

/// Driver for ASUS routers (stock firmware and AsusWRT-Merlin).
///
/// Authentication is performed by POSTing a Base64-encoded `user:pass` string
/// as the `login_authorization` form field to `/login.cgi`. The server returns
/// an `auth_token` cookie that must be included in subsequent requests.
///
/// NVRAM-based hooks via `/appGet.cgi` are used to read configuration values.
class AsusDriver implements RouterDriver {
  AsusDriver({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  @override
  String get driverName => 'AsusDriver';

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
    final encoded = base64Encode(utf8.encode('$username:$password'));
    try {
      final response = await dio.post<dynamic>(
        '$baseUrl/login.cgi',
        data: 'login_authorization=$encoded',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          followRedirects: false,
          validateStatus: (s) => s != null && s < 500,
        ),
      );

      // Auth token is returned either in Set-Cookie or in JSON body.
      final cookieHeader = response.headers.value('set-cookie') ?? '';
      final tokenMatch =
          RegExp(r'auth_token=([A-Za-z0-9_\-]+)').firstMatch(cookieHeader);
      final authToken = tokenMatch?.group(1);

      if (authToken != null) {
        return AuthResultModel(
          authenticated: true,
          token: authToken,
          sessionCookie: 'auth_token=$authToken',
          method: 'asus_cookie',
        );
      }

      // Some builds return JSON with asus_token.
      if (response.data is Map) {
        final body = response.data as Map<String, dynamic>;
        final token = body['asus_token'] as String?;
        if (token != null) {
          return AuthResultModel(
            authenticated: true,
            token: token,
            sessionCookie: 'auth_token=$token',
            method: 'asus_cookie',
          );
        }
      }

      if ((response.statusCode ?? 0) == 200) {
        return const AuthResultModel(
          authenticated: false,
          method: 'asus_cookie',
          error: 'AUTH_FAILED',
        );
      }

      return const AuthResultModel(
        authenticated: false,
        method: 'asus_cookie',
        error: 'AUTH_FAILED',
      );
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_asus_token',
          sessionCookie: 'auth_token=demo_asus_token',
          method: 'asus_cookie',
        );
      }
      throw AuthException(
        message: 'ASUS login failed: ${e.message}',
        code: 'ASUS_AUTH_ERROR',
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
      final response = await dio.get<String>(
        '$baseUrl/appGet.cgi?hook=nvram_get(wl0_ssid,wl0_wpa_psk,wl0_auth_mode_x)',
        options: _cookieOptions(session),
      );
      final body = response.data ?? '';
      // ASUS returns: {"wl0_ssid":"MyWifi","wl0_wpa_psk":"pass","wl0_auth_mode_x":"psk2"}
      final json = _tryDecodeJson(body);
      return WifiInfoModel(
        ssid: json?['wl0_ssid'] as String?,
        password: json?['wl0_wpa_psk'] as String?,
        securityMode: json?['wl0_auth_mode_x'] as String?,
        band: '2.4GHz',
        enabled: true,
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
        '$baseUrl/apply.cgi',
        data: 'action_mode=apply&wl0_wpa_psk=$newPassword',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _cookieHeader(session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change Wi-Fi password: ${e.message}',
          code: 'ASUS_WIFI_PWD_ERROR',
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
        '$baseUrl/apply.cgi',
        data: 'action_mode=apply&wl0_ssid=$newSsid',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _cookieHeader(session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change SSID: ${e.message}',
          code: 'ASUS_SSID_ERROR',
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
      final response = await dio.get<String>(
        '$baseUrl/appGet.cgi?hook=get_clientlist()',
        options: _cookieOptions(session),
      );
      final json = _tryDecodeJson(response.data ?? '');
      final rawList = json?['get_clientlist'] as String? ?? '';
      return _parseClientList(rawList);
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
        '$baseUrl/apply.cgi',
        data: 'action_mode=reboot',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _cookieHeader(session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Reboot failed: ${e.message}',
          code: 'ASUS_REBOOT_ERROR',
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
      final response = await dio.get<String>(
        '$baseUrl/appGet.cgi?hook=wanlink()',
        options: _cookieOptions(session),
      );
      final json = _tryDecodeJson(response.data ?? '');
      return WanInfoModel(
        wanIp: json?['wanlink_ipaddr'] as String?,
        gateway: json?['wanlink_gateway'] as String?,
        dns1: json?['wanlink_dns'] as String?,
        connectionType: json?['wanlink_type'] as String?,
        connected: json?['wanlink_status'] == '1',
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
      final response = await dio.get<String>(
        '$baseUrl/appGet.cgi?hook=nvram_get(firmver)',
        options: _cookieOptions(session),
      );
      final json = _tryDecodeJson(response.data ?? '');
      return json?['firmver'] as String? ?? '3.x.x (demo)';
    } catch (_) {
      return '3.x.x (demo)';
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Dio _buildDio(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return _dioClient.createLanDio(host);
  }

  Options _cookieOptions(SessionModel session) {
    return Options(headers: _cookieHeader(session));
  }

  Map<String, dynamic> _cookieHeader(SessionModel session) {
    return {
      if (session.sessionCookie != null) 'Cookie': session.sessionCookie,
    };
  }

  Map<String, dynamic>? _tryDecodeJson(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  List<ConnectedDeviceModel> _parseClientList(String raw) {
    // ASUS format: MAC>IP>name>type|MAC>IP>name>type|...
    final entries = raw.split('|').where((e) => e.contains('>'));
    return entries.map((entry) {
      final parts = entry.split('>');
      return ConnectedDeviceModel(
        macAddress: parts.elementAtOrNull(0),
        ipAddress: parts.elementAtOrNull(1),
        hostname: parts.elementAtOrNull(2),
        connectionType: parts.elementAtOrNull(3) == '1' ? 'WiFi' : 'Ethernet',
        isOnline: true,
      );
    }).toList();
  }

  bool _isNetworkError(DioException e) {
    return e.type != DioExceptionType.badResponse;
  }

  // ---------------------------------------------------------------------------
  // Demo fallbacks
  // ---------------------------------------------------------------------------

  WifiInfoModel _demoWifiInfo() => const WifiInfoModel(
        ssid: 'ASUS_RT_Demo',
        password: 'asus_demo_pass',
        securityMode: 'psk2',
        channel: '11',
        band: '2.4GHz',
        enabled: true,
        mode: '11g mixed',
        channelWidth: '20MHz',
        maxTxRate: '150Mbps',
        wirelessMac: '11:22:33:44:55:11',
        wdsStatus: 'Disabled',
        wirelessRadio: true,
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '203.0.113.77',
        gateway: '203.0.113.1',
        dns1: '8.8.8.8',
        dns2: '8.8.4.4',
        connectionType: 'DHCP',
        connected: true,
        uptime: '1d 4h 22m',
        lanMac: '11:22:33:44:55:10',
        lanIp: '192.168.50.1',
        lanSubnetMask: '255.255.255.0',
        hardwareVersion: 'RT-AX58U v2',
        wanMac: '11:22:33:44:55:12',
        subnetMask: '255.255.255.240',
        bytesReceived: '85,420,100 Bytes',
        bytesSent: '21,940,300 Bytes',
        packetsReceived: '65,920 Packets',
        packetsSent: '38,100 Packets',
      );

  List<ConnectedDeviceModel> _demoClients() => const [
        ConnectedDeviceModel(
          hostname: 'asus-demo-device-1',
          macAddress: '11:22:33:44:55:01',
          ipAddress: '192.168.50.101',
          connectionType: 'WiFi',
          isOnline: true,
        ),
        ConnectedDeviceModel(
          hostname: 'asus-demo-device-2',
          macAddress: '11:22:33:44:55:02',
          ipAddress: '192.168.50.102',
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
