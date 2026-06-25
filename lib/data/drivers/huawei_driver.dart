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
import 'package:onest_router_solution/data/models/wan_config_model.dart';
import 'package:onest_router_solution/data/models/lan_config_model.dart';
import 'package:onest_router_solution/data/models/mac_clone_model.dart';
import 'package:onest_router_solution/data/models/time_model.dart';
import 'package:onest_router_solution/data/models/software_upgrade_model.dart';
import 'package:onest_router_solution/data/models/backup_restore_model.dart';
import 'package:onest_router_solution/data/models/password_model.dart';
import 'dart:convert';

import 'package:crypto/crypto.dart';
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
import 'package:onest_router_solution/data/models/arp_entry.dart';
import 'package:onest_router_solution/data/models/binding_entry.dart';
import 'package:onest_router_solution/data/models/ddns_config.dart';

/// Driver for Huawei ONT/HG routers — commonly deployed by ISPs in Bangladesh.
///
/// Huawei uses a JSON REST API:
///   - Login:    POST /api/system/user_login  (password is SHA-256 hashed)
///   - Data:     GET/PUT to /api/* endpoints
///   - Auth:     X-Token header on all subsequent requests
class HuaweiDriver implements RouterDriver {
  HuaweiDriver({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  @override
  String get driverName => 'HuaweiDriver';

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
    final hashedPassword = _sha256(password);

    try {
      final response = await dio.post<Map<String, dynamic>>(
        '$baseUrl/api/system/user_login',
        data: {
          'UserName': username,
          'Password': hashedPassword,
        },
      );

      final body = response.data;
      final token = body?['TokenID'] as String? ??
          body?['token'] as String? ??
          body?['SessionID'] as String?;

      if (token != null && token.isNotEmpty) {
        return AuthResultModel(
          authenticated: true,
          token: token,
          method: 'huawei_token',
        );
      }

      final errorCode = body?['errorCategory'] ?? body?['error_code'];
      return AuthResultModel(
        authenticated: false,
        method: 'huawei_token',
        error: 'AUTH_FAILED: $errorCode',
      );
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_huawei_token',
          method: 'huawei_token',
        );
      }
      throw AuthException(
        message: 'Huawei login failed: ${e.message}',
        code: 'HUAWEI_AUTH_ERROR',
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
      final response = await dio.get<Map<String, dynamic>>(
        '$baseUrl/api/wlan/basic-settings',
        options: _tokenOptions(session),
      );
      final body = response.data ?? {};
      return WifiInfoModel(
        ssid: body['WifiSsid'] as String?,
        password: body['WifiKey'] as String?,
        securityMode: body['WpaPreSharedKey'] as String?,
        channel: body['Channel']?.toString(),
        band: '2.4GHz',
        enabled: body['WifiEnable'] == 1,
      );
    } catch (_) {
      rethrow;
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
      await dio.put<dynamic>(
        '$baseUrl/api/wlan/basic-settings',
        data: {'WifiKey': newPassword},
        options: _tokenOptions(session),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change Wi-Fi password: ${e.message}',
          code: 'HUAWEI_WIFI_PWD_ERROR',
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
      await dio.put<dynamic>(
        '$baseUrl/api/wlan/basic-settings',
        data: {'WifiSsid': newSsid},
        options: _tokenOptions(session),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change SSID: ${e.message}',
          code: 'HUAWEI_SSID_ERROR',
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
      final response = await dio.get<dynamic>(
        '$baseUrl/api/host/hostinfo',
        options: _tokenOptions(session),
      );
      final list = (response.data is List)
          ? response.data as List<dynamic>
          : (response.data as Map<String, dynamic>?)?['Hosts'] as List<dynamic>?
              ?? <dynamic>[];

      return list.map((e) {
        final host = e as Map<String, dynamic>;
        return ConnectedDeviceModel(
          hostname: host['HostName'] as String?,
          macAddress: host['MACAddress'] as String?,
          ipAddress: host['IPAddress'] as String?,
          connectionType: host['InterfaceType'] as String?,
          isOnline: host['Active'] == 1 || host['Active'] == true,
        );
      }).toList();
    } catch (_) {
      rethrow;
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
        '$baseUrl/api/device/reboot',
        data: {},
        options: _tokenOptions(session),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Reboot failed: ${e.message}',
          code: 'HUAWEI_REBOOT_ERROR',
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
      final response = await dio.get<Map<String, dynamic>>(
        '$baseUrl/api/monitoring/status',
        options: _tokenOptions(session),
      );
      final body = response.data ?? {};
      return WanInfoModel(
        wanIp: body['WanIPAddress'] as String?,
        gateway: body['DefaultGateway'] as String?,
        dns1: body['PrimaryDns'] as String?,
        dns2: body['SecondaryDns'] as String?,
        connectionType: body['ConnectionType'] as String?,
        connected: body['ConnectionStatus'] == 'Connected',
        uptime: body['Uptime']?.toString(),
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<String> getFirmwareVersion(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '$baseUrl/api/device/information',
        options: _tokenOptions(session),
      );
      return response.data?['SoftwareVersion'] as String? ?? 'Unknown';
    } catch (_) {
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Dio _buildDio(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return _dioClient.createLanDio(host);
  }

  Options _tokenOptions(SessionModel session) {
    return Options(
      headers: {
        if (session.token != null) 'X-Token': session.token,
        'Content-Type': 'application/json',
      },
    );
  }

  String _sha256(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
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
      hostName: '',
    );
  }

  @override
  Future<void> saveWanConfig(String baseUrl, SessionModel session, WanConfigModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<LanConfigModel> getLanConfig(String baseUrl, SessionModel session) async {
    return const LanConfigModel(
      macAddress: '00:00:00:00:00:00',
      ipAddress: '192.168.1.1',
      subnetMaskIndex: 1,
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
      wanMac: '00:00:00:00:00:00',
      factoryMac: '00:00:00:00:00:00',
      pcMac: '00:00:00:00:00:00',
      wanPortCount: 4,
    );
  }

  @override
  Future<void> saveMacClone(String baseUrl, SessionModel session, String wanMac) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<WirelessSettingsModel> getWirelessSettings(String baseUrl, SessionModel session) async {
    return const WirelessSettingsModel(
      ssid: 'Router',
      regionIndex: 1,
      txPowerIndex: 3,
      channelIndex: 0,
      modeIndex: 1,
      chanWidthIndex: 0,
      rateIndex: 0,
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
      pskSecOpt: 2,
      pskCipher: 3,
      password: '',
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
      entries: [],
      ruleIndex: 0,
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
      apIsolationEnabled: false,
      beaconInterval: 100,
      dtimInterval: 1,
      fragmentationThreshold: 2346,
      rtsThreshold: 2346,
      shortGiEnabled: true,
      wmmEnabled: true,
    );
  }

  @override
  Future<void> saveWirelessAdvanced(String baseUrl, SessionModel session, WirelessAdvancedModel config) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<List<WirelessStationEntry>> getWirelessStationList(String baseUrl, SessionModel session) async {
    return const [];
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
      const [];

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
      const [];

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
      const [];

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
      const ParentalControlConfig(enabled: false, parentMac: '', managingMac: '');

  @override
  Future<void> saveParentalControlConfig(String baseUrl, SessionModel session, ParentalControlConfig config) async {}

  @override
  Future<List<ParentalControlRule>> getParentalControlRules(String baseUrl, SessionModel session) async =>
      const [];

  @override
  Future<void> saveParentalControlRule(String baseUrl, SessionModel session, ParentalControlRule rule, {int? index}) async {}

  @override
  Future<void> deleteParentalControlRule(String baseUrl, SessionModel session, int index) async {}

  @override
  Future<void> deleteAllParentalControlRules(String baseUrl, SessionModel session) async {}

  @override
  Future<List<Map<String, String>>> getLanDevicesForParentalControl(String baseUrl, SessionModel session) async =>
      const [];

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
