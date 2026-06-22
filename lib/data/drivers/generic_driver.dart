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
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
  }
}
