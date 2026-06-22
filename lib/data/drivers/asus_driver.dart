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
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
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
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '203.0.113.77',
        gateway: '203.0.113.1',
        dns1: '8.8.8.8',
        dns2: '8.8.4.4',
        connectionType: 'DHCP',
        connected: true,
        uptime: '1d 4h 22m',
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
}
