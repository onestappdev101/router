import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';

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
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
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
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '203.0.113.88',
        gateway: '203.0.113.1',
        dns1: '1.1.1.1',
        dns2: '1.0.0.1',
        connectionType: 'PPPoE',
        connected: true,
        uptime: '5d 2h 10m',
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
}
