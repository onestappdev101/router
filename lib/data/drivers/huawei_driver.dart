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
      final response = await dio.get<Map<String, dynamic>>(
        '$baseUrl/api/device/information',
        options: _tokenOptions(session),
      );
      return response.data?['SoftwareVersion'] as String? ?? '1.x (demo)';
    } catch (_) {
      return '1.x (demo)';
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
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
  }

  // ---------------------------------------------------------------------------
  // Demo fallbacks
  // ---------------------------------------------------------------------------

  WifiInfoModel _demoWifiInfo() => const WifiInfoModel(
        ssid: 'Huawei_ONT_Demo',
        password: 'huawei1234',
        securityMode: 'WPA2PSK',
        channel: '6',
        band: '2.4GHz',
        enabled: true,
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '103.100.200.50',
        gateway: '103.100.200.1',
        dns1: '8.8.8.8',
        dns2: '8.8.4.4',
        connectionType: 'PPPoE',
        connected: true,
        uptime: '10d 5h 00m',
      );

  List<ConnectedDeviceModel> _demoClients() => const [
        ConnectedDeviceModel(
          hostname: 'huawei-demo-1',
          macAddress: 'DE:AD:BE:EF:00:01',
          ipAddress: '192.168.100.101',
          connectionType: 'WiFi',
          isOnline: true,
        ),
        ConnectedDeviceModel(
          hostname: 'huawei-demo-2',
          macAddress: 'DE:AD:BE:EF:00:02',
          ipAddress: '192.168.100.102',
          connectionType: 'Ethernet',
          isOnline: false,
        ),
      ];
}
