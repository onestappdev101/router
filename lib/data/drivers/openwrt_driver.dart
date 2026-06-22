import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';

/// Driver for OpenWrt devices using the LuCI JSON-RPC API.
///
/// Authentication returns an auth token from `/cgi-bin/luci/rpc/auth`.
/// Subsequent calls post to `/cgi-bin/luci/rpc/<service>?auth=<token>`.
///
/// All methods fall back to simulated responses when a network error occurs.
class OpenwrtDriver implements RouterDriver {
  OpenwrtDriver({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  @override
  String get driverName => 'OpenWrtDriver';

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
        '$baseUrl/cgi-bin/luci/rpc/auth',
        data: {
          'id': 1,
          'method': 'login',
          'params': [username, password],
        },
      );

      final token = response.data?['result'] as String?;

      if (token != null &&
          token.isNotEmpty &&
          token != '0000000000000000000000000000000000000000000000000000000000000000') {
        return AuthResultModel(
          authenticated: true,
          token: token,
          method: 'openwrt_luci',
        );
      }

      return const AuthResultModel(
        authenticated: false,
        method: 'openwrt_luci',
        error: 'AUTH_FAILED',
      );
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_openwrt_token',
          method: 'openwrt_luci',
        );
      }
      throw AuthException(
        message: 'OpenWrt login failed: ${e.message}',
        code: 'OPENWRT_AUTH_ERROR',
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
        '$baseUrl/cgi-bin/luci/rpc/uci?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'get_all',
          'params': ['wireless'],
        },
      );
      final result =
          response.data?['result'] as Map<String, dynamic>? ?? {};
      // Try to find the first wifi-iface section.
      Map<String, dynamic>? iface;
      for (final value in result.values) {
        if (value is Map<String, dynamic> &&
            value['.type'] == 'wifi-iface') {
          iface = value;
          break;
        }
      }

      return WifiInfoModel(
        ssid: iface?['ssid'] as String?,
        password: iface?['key'] as String?,
        securityMode: iface?['encryption'] as String?,
        band: '2.4GHz',
        enabled: iface?['disabled'] != '1',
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
      // Set via UCI: uci set wireless.<section>.key = newPassword
      await dio.post<dynamic>(
        '$baseUrl/cgi-bin/luci/rpc/uci?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'set',
          'params': ['wireless', '@wifi-iface[0]', 'key', newPassword],
        },
      );
      await _uciCommit(dio, baseUrl, session);
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change Wi-Fi password: ${e.message}',
          code: 'OPENWRT_WIFI_PWD_ERROR',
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
        '$baseUrl/cgi-bin/luci/rpc/uci?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'set',
          'params': ['wireless', '@wifi-iface[0]', 'ssid', newSsid],
        },
      );
      await _uciCommit(dio, baseUrl, session);
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change SSID: ${e.message}',
          code: 'OPENWRT_SSID_ERROR',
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
        '$baseUrl/cgi-bin/luci/rpc/sys?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'net.wireless_assoclist',
          'params': [],
        },
      );
      final result = response.data?['result'];
      if (result is List) {
        return result.map((e) {
          final device = e as Map<String, dynamic>;
          return ConnectedDeviceModel(
            macAddress: device['mac'] as String? ?? device['MAC'] as String?,
            signalStrength: device['signal']?.toString(),
            connectionType: 'WiFi',
            isOnline: true,
          );
        }).toList();
      }
      return _demoClients();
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
        '$baseUrl/cgi-bin/luci/rpc/sys?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'reboot',
          'params': [],
        },
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Reboot failed: ${e.message}',
          code: 'OPENWRT_REBOOT_ERROR',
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
        '$baseUrl/cgi-bin/luci/rpc/sys?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'net.ifconfig',
          'params': [],
        },
      );
      final result = response.data?['result'];
      if (result is Map) {
        final wan = (result as Map<String, dynamic>)['wan'] as Map<String, dynamic>? ?? {};
        return WanInfoModel(
          wanIp: wan['addr'] as String?,
          gateway: wan['gw'] as String?,
          connectionType: 'DHCP',
          connected: wan['up'] == true,
        );
      }
      return _demoWanInfo();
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
        '$baseUrl/cgi-bin/luci/rpc/sys?auth=${session.token ?? ''}',
        data: {
          'id': 1,
          'method': 'exec',
          'params': ['cat /etc/openwrt_release'],
        },
      );
      final raw = response.data?['result'] as String? ?? '';
      final match = RegExp(r"DISTRIB_RELEASE='([^']+)'").firstMatch(raw);
      return match?.group(1) ?? 'OpenWrt (demo)';
    } catch (_) {
      return 'OpenWrt (demo)';
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Dio _buildDio(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    return _dioClient.createLanDio(host);
  }

  Future<void> _uciCommit(
    Dio dio,
    String baseUrl,
    SessionModel session,
  ) async {
    await dio.post<dynamic>(
      '$baseUrl/cgi-bin/luci/rpc/uci?auth=${session.token ?? ''}',
      data: {
        'id': 1,
        'method': 'commit',
        'params': ['wireless'],
      },
    );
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
        ssid: 'OpenWrt_Demo',
        password: 'openwrt_pass',
        securityMode: 'psk2',
        channel: '1',
        band: '2.4GHz',
        enabled: true,
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '10.0.0.100',
        gateway: '10.0.0.1',
        dns1: '8.8.8.8',
        connectionType: 'DHCP',
        connected: true,
        uptime: '3d 6h 15m',
      );

  List<ConnectedDeviceModel> _demoClients() => const [
        ConnectedDeviceModel(
          hostname: 'openwrt-client-1',
          macAddress: 'BA:DC:AF:E0:00:01',
          ipAddress: '192.168.1.10',
          connectionType: 'WiFi',
          isOnline: true,
        ),
      ];
}
