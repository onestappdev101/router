import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';
import 'package:onest_router_solution/data/models/connected_device_model.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/models/wan_info_model.dart';
import 'package:onest_router_solution/data/models/wifi_info_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';

/// Driver for legacy TP-Link routers (Archer C-series with older firmware).
///
/// These routers use an HTML form-based interface at `/userRpm/*` endpoints.
/// The session token (`stok`) is embedded in redirect URLs after a successful
/// login POST.
///
/// All methods fall back to simulated (demo) responses when the real HTTP call
/// fails, so the UI remains functional for demonstration purposes.
class TplinkOldDriver implements RouterDriver {
  TplinkOldDriver({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  @override
  String get driverName => 'TPLinkOldDriver';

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
      final response = await dio.post<String>(
        '$baseUrl/userRpm/LoginRpm.htm',
        data: 'Save=Save&referer=http%3A%2F%2F$baseUrl%2F'
            '&Username=$username&Password=$password',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          followRedirects: false,
          validateStatus: (s) => s != null && s < 400,
          headers: {
            'Referer': baseUrl,
          },
        ),
      );

      final location =
          response.headers.value('location') ?? response.data ?? '';
      final stokMatch = RegExp(r'/userRpm/([A-Za-z0-9]+)/').firstMatch(location);
      final stok = stokMatch?.group(1);

      if (stok != null && stok.isNotEmpty) {
        return AuthResultModel(
          authenticated: true,
          token: stok,
          method: 'form_redirect',
        );
      }

      // Some firmware versions return 200 with a welcome page body.
      if ((response.statusCode ?? 0) == 200 &&
          (response.data?.contains('userRpm') ?? false)) {
        return const AuthResultModel(
          authenticated: true,
          token: 'legacy_session',
          method: 'form_redirect',
        );
      }

      return const AuthResultModel(
        authenticated: false,
        method: 'form_redirect',
        error: 'AUTH_FAILED',
      );
    } on DioException catch (e) {
      // Demo fallback
      if (_isNetworkError(e)) {
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_stok',
          method: 'form_redirect',
        );
      }
      throw AuthException(
        message: 'TP-Link old login failed: ${e.message}',
        code: 'TPLINK_OLD_AUTH_ERROR',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Wi-Fi
  // ---------------------------------------------------------------------------

  @override
  Future<WifiInfoModel> getWifiInfo(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/WlanNetworkRpm.htm',
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      return WifiInfoModel(
        ssid: _parseHtmlField(html, 'ssid1') ??
            _parseHtmlField(html, 'ap_name'),
        securityMode: _parseHtmlField(html, 'security_type'),
        channel: _parseHtmlField(html, 'channel'),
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
        '$baseUrl/userRpm/WlanSecurityRpm.htm',
        data: 'Save=Save&wpa_psk=$newPassword',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change Wi-Fi password: ${e.message}',
          code: 'TPLINK_OLD_WIFI_PWD_ERROR',
        );
      }
      // Silently ignore demo environment errors.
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
        '$baseUrl/userRpm/WlanNetworkRpm.htm',
        data: 'Save=Save&ssid1=$newSsid',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to change SSID: ${e.message}',
          code: 'TPLINK_OLD_SSID_ERROR',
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
        '$baseUrl/userRpm/AssignedIpAddrListRpm.htm',
        options: _sessionOptions(session),
      );
      return _parseClientsHtml(response.data ?? '');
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
        '$baseUrl/userRpm/SysRebootRpm.htm',
        data: 'Reboot=Reboot',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Reboot failed: ${e.message}',
          code: 'TPLINK_OLD_REBOOT_ERROR',
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // WAN / Firmware
  // ---------------------------------------------------------------------------

  @override
  Future<WanInfoModel> getWanInfo(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/StatusRpm.htm',
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      return WanInfoModel(
        wanIp: _parseHtmlField(html, 'wan_ip') ?? '0.0.0.0',
        gateway: _parseHtmlField(html, 'gateway'),
        dns1: _parseHtmlField(html, 'dns1'),
        connectionType: _parseHtmlField(html, 'wan_type') ?? 'DHCP',
        connected: true,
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
        '$baseUrl/userRpm/StatusRpm.htm',
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      return _parseHtmlField(html, 'firmware_version') ?? '3.x.x (demo)';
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

  Options _sessionOptions(SessionModel session) {
    return Options(
      headers: {
        if (session.token != null)
          'Cookie': 'Authorization=Basic ${session.token}',
        'Referer': session.baseUrl,
      },
    );
  }

  Map<String, dynamic> _refererHeader(String baseUrl, SessionModel session) {
    return {
      'Referer': baseUrl,
      if (session.token != null)
        'Cookie': 'Authorization=Basic ${session.token}',
    };
  }

  /// Very naive HTML field extractor — looks for JS array assignments like
  /// `var ssid1 = ["HomeNetwork"];`
  String? _parseHtmlField(String html, String fieldName) {
    final pattern = RegExp('$fieldName\\s*=\\s*\\[?"?([^"\\];,]+)"?');
    return pattern.firstMatch(html)?.group(1)?.trim();
  }

  List<ConnectedDeviceModel> _parseClientsHtml(String html) {
    final rows = RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true)
        .allMatches(html)
        .map((m) => m.group(1) ?? '')
        .toList();

    final devices = <ConnectedDeviceModel>[];
    for (final row in rows) {
      final cells = RegExp(r'<td[^>]*>(.*?)</td>')
          .allMatches(row)
          .map((m) => m.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim())
          .toList();
      if (cells.length >= 3) {
        devices.add(ConnectedDeviceModel(
          hostname: cells[0],
          macAddress: cells[1],
          ipAddress: cells[2],
          connectionType: 'WiFi',
          isOnline: true,
        ));
      }
    }
    return devices.isEmpty ? _demoClients() : devices;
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
        ssid: 'TP-Link_Demo',
        password: 'demo1234',
        securityMode: 'WPA2-PSK',
        channel: '6',
        band: '2.4GHz',
        enabled: true,
      );

  WanInfoModel _demoWanInfo() => const WanInfoModel(
        wanIp: '203.0.113.42',
        gateway: '203.0.113.1',
        dns1: '8.8.8.8',
        dns2: '8.8.4.4',
        connectionType: 'DHCP',
        connected: true,
        uptime: '2d 14h 30m',
      );

  List<ConnectedDeviceModel> _demoClients() => const [
        ConnectedDeviceModel(
          hostname: 'android-phone',
          macAddress: 'AA:BB:CC:DD:EE:01',
          ipAddress: '192.168.0.101',
          connectionType: 'WiFi',
          isOnline: true,
        ),
        ConnectedDeviceModel(
          hostname: 'laptop',
          macAddress: 'AA:BB:CC:DD:EE:02',
          ipAddress: '192.168.0.102',
          connectionType: 'Ethernet',
          isOnline: true,
        ),
      ];
}
