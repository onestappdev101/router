import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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
import 'package:onest_router_solution/data/models/wireless_settings_model.dart';
import 'package:onest_router_solution/data/models/wireless_security_model.dart';
import 'package:onest_router_solution/data/models/wireless_mac_filter_model.dart';
import 'package:onest_router_solution/data/models/wireless_advanced_model.dart';
import 'package:onest_router_solution/data/models/wireless_station_entry.dart';
import 'package:onest_router_solution/data/models/dhcp_settings_model.dart';
import 'package:onest_router_solution/data/models/dhcp_client_entry.dart';
import 'package:onest_router_solution/data/models/dhcp_reservation_entry.dart';
import 'package:onest_router_solution/data/models/virtual_server_entry.dart';
import 'package:onest_router_solution/data/models/port_trigger_entry.dart';
import 'package:onest_router_solution/data/models/dmz_model.dart';
import 'package:onest_router_solution/data/models/upnp_model.dart';
import 'package:onest_router_solution/data/models/parental_control_model.dart';
import 'package:onest_router_solution/data/models/ac_schedule_entry.dart';
import 'package:onest_router_solution/data/models/ac_target_entry.dart';
import 'package:onest_router_solution/data/models/ac_host_entry.dart';
import 'package:onest_router_solution/data/models/ac_rule_entry.dart';
import 'package:onest_router_solution/data/models/static_route_entry.dart';
import 'package:onest_router_solution/data/models/system_route_entry.dart';
import 'package:onest_router_solution/data/models/bandwidth_settings.dart';
import 'package:onest_router_solution/data/models/bandwidth_rule_entry.dart';
import 'package:onest_router_solution/data/models/arp_entry.dart';
import 'package:onest_router_solution/data/models/binding_entry.dart';
import 'package:onest_router_solution/data/models/ddns_config.dart';
import 'package:onest_router_solution/data/models/time_model.dart';
import 'package:onest_router_solution/data/models/software_upgrade_model.dart';
import 'package:onest_router_solution/data/models/backup_restore_model.dart';
import 'package:onest_router_solution/data/models/password_model.dart';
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
    debugPrint('[TP_OLD_DBG] login() called — baseUrl: $baseUrl, username: $username');
    final dio = _buildDio(baseUrl);
    final encoded = base64Encode(utf8.encode('$username:$password'));
    debugPrint('[TP_OLD_DBG] login() base64 encoded creds: $encoded');

    // 1. Try old form login POST
    try {
      debugPrint('[TP_OLD_DBG] Attempt 1: POST /userRpm/LoginRpm.htm');
      final response = await dio.post<String>(
        '$baseUrl/userRpm/LoginRpm.htm',
        data: 'Save=Save&referer=${Uri.encodeComponent(baseUrl)}%2F'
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

      debugPrint('[TP_OLD_DBG] Attempt 1 response — status: ${response.statusCode}');
      debugPrint('[TP_OLD_DBG] Attempt 1 headers: ${response.headers.map}');
      debugPrint('[TP_OLD_DBG] Attempt 1 body (first 500): ${response.data?.toString().substring(0, (response.data?.length ?? 0).clamp(0, 500))}');

      // Extract session cookie from the login response (if present)
      String? sessionCookie;
      final setCookie = response.headers.value('set-cookie');
      if (setCookie != null && setCookie.isNotEmpty) {
        sessionCookie = setCookie.split(';').first.trim();
        debugPrint('[TP_OLD_DBG] Attempt 1 extracted sessionCookie: $sessionCookie');
      } else {
        debugPrint('[TP_OLD_DBG] Attempt 1: no Set-Cookie header found');
      }

      final location =
          response.headers.value('location') ?? response.data ?? '';
      debugPrint('[TP_OLD_DBG] Attempt 1 location/body: $location');
      final stokMatch = RegExp(r'/userRpm/([A-Za-z0-9]+)/').firstMatch(location);
      final stok = stokMatch?.group(1);
      debugPrint('[TP_OLD_DBG] Attempt 1 extracted stok: $stok');

      if (stok != null && stok.isNotEmpty) {
        debugPrint('[TP_OLD_DBG] Attempt 1 SUCCESS — form_redirect with stok: $stok');
        return AuthResultModel(
          authenticated: true,
          token: stok,
          sessionCookie: sessionCookie,
          method: 'form_redirect',
        );
      }

      if ((response.statusCode ?? 0) == 200 &&
          (response.data?.contains('userRpm') ?? false)) {
        debugPrint('[TP_OLD_DBG] Attempt 1 SUCCESS — form_redirect with legacy_session');
        return AuthResultModel(
          authenticated: true,
          token: 'legacy_session',
          sessionCookie: sessionCookie,
          method: 'form_redirect',
        );
      }

      debugPrint('[TP_OLD_DBG] Attempt 1: no stok/legacy_session match — falling through');
    } on DioException catch (e) {
      debugPrint('[TP_OLD_DBG] Attempt 1 DioException — type: ${e.type}, message: ${e.message}');
      // Even on network error (e.g. connection reset from malformed request), fall
      // through to Basic auth attempts instead of giving up immediately.
      debugPrint('[TP_OLD_DBG] Attempt 1 failed — proceeding to attempt 2 (Basic auth)');
    }

    // 2. Try HTTP Basic Auth on '/userRpm/StatusRpm.htm'
    try {
      debugPrint('[TP_OLD_DBG] Attempt 2: GET /userRpm/StatusRpm.htm with Basic auth');
      final response = await dio.get<String>(
        '$baseUrl/userRpm/StatusRpm.htm',
        options: Options(
          headers: {'Authorization': 'Basic $encoded'},
          validateStatus: (s) => s != null && s < 600,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      debugPrint('[TP_OLD_DBG] Attempt 2 response — status: $statusCode');
      if (statusCode == 200 || (statusCode != 401 && statusCode < 400)) {
        debugPrint('[TP_OLD_DBG] Attempt 2 SUCCESS — basic auth, token: $encoded');
        return AuthResultModel(
          authenticated: true,
          token: encoded,
          method: 'basic',
        );
      }
      debugPrint('[TP_OLD_DBG] Attempt 2 returned status $statusCode — not accepting');
    } on DioException catch (e) {
      debugPrint('[TP_OLD_DBG] Attempt 2 DioException — type: ${e.type}, message: ${e.message}');
      if (_isNetworkError(e)) {
        debugPrint('[TP_OLD_DBG] Attempt 2 network error — returning demo_stok');
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_stok',
          method: 'form_redirect',
        );
      }
    }

    // 3. Try HTTP Basic Auth on root '/'
    try {
      debugPrint('[TP_OLD_DBG] Attempt 3: GET / with Basic auth');
      final response = await dio.get<dynamic>(
        baseUrl,
        options: Options(
          headers: {'Authorization': 'Basic $encoded'},
          validateStatus: (s) => s != null && s < 600,
        ),
      );

      final statusCode = response.statusCode ?? 0;
      debugPrint('[TP_OLD_DBG] Attempt 3 response — status: $statusCode');
      if (statusCode == 200 || (statusCode != 401 && statusCode < 400)) {
        debugPrint('[TP_OLD_DBG] Attempt 3 SUCCESS — basic auth, token: $encoded');
        return AuthResultModel(
          authenticated: true,
          token: encoded,
          method: 'basic',
        );
      }
      debugPrint('[TP_OLD_DBG] Attempt 3 returned status $statusCode — not accepting');
    } on DioException catch (e) {
      debugPrint('[TP_OLD_DBG] Attempt 3 DioException — type: ${e.type}, message: ${e.message}');
      if (_isNetworkError(e)) {
        debugPrint('[TP_OLD_DBG] Attempt 3 network error — returning demo_stok');
        return const AuthResultModel(
          authenticated: true,
          token: 'demo_stok',
          method: 'form_redirect',
        );
      }
    }

    debugPrint('[TP_OLD_DBG] All auth attempts FAILED');
    return const AuthResultModel(
      authenticated: false,
      method: 'basic',
      error: 'AUTH_FAILED',
    );
  }

  // ---------------------------------------------------------------------------
  // Wi-Fi
  // ---------------------------------------------------------------------------

  @override
  Future<WifiInfoModel> getWifiInfo(String baseUrl, SessionModel session) async {
    debugPrint('[TP_OLD_DBG] getWifiInfo() called — baseUrl: $baseUrl, authMethod: ${session.authMethod}, token: ${session.token}, sessionCookie: ${session.sessionCookie}');
    final dio = _buildDio(baseUrl);
    String? wifiPassword;

    try {
      final wifiUrl = _buildUrl(baseUrl, 'WlanSecurityRpm.htm', session);
      debugPrint('[TP_OLD_DBG] getWifiInfo fetching password from: $wifiUrl');
      final pwdResponse = await dio.get<String>(
        wifiUrl,
        options: _sessionOptions(session),
      );
      final pwdHtml = pwdResponse.data ?? '';
      debugPrint('[TP_OLD_DBG] getWifiInfo password page (first 300): ${pwdHtml.substring(0, pwdHtml.length.clamp(0, 300))}');
      wifiPassword = _parseHtmlField(pwdHtml, 'wpa_psk') ??
          _parseHtmlField(pwdHtml, 'key1');
      debugPrint('[TP_OLD_DBG] getWifiInfo extracted password: $wifiPassword');
    } catch (e) {
      debugPrint('[TP_OLD_DBG] getWifiInfo password fetch failed: $e');
    }

    try {
      final statusUrl = _buildUrl(baseUrl, 'StatusRpm.htm', session);
      debugPrint('[TP_OLD_DBG] getWifiInfo fetching StatusRpm from: $statusUrl');
      final response = await dio.get<String>(
        statusUrl,
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      debugPrint('[TP_OLD_DBG] getWifiInfo StatusRpm response length: ${html.length}');
      debugPrint('[TP_OLD_DBG] getWifiInfo StatusRpm (first 500): ${html.substring(0, html.length.clamp(0, 500))}');

      final wlanPara = _parseJsArray(html, 'wlanPara');
      final rateTable = _parseJsArray(html, 'rateTable');

      debugPrint('[TP_OLD_DBG] getWifiInfo wlanPara (count=${wlanPara.length}): $wlanPara');
      debugPrint('[TP_OLD_DBG] getWifiInfo rateTable (count=${rateTable.length}): $rateTable');

      if (wlanPara.isEmpty) {
        debugPrint('[TP_OLD_DBG] getWifiInfo wlanPara EMPTY — throwing');
        throw Exception('No wifi data from router');
      }
      
      final wirelessRadioEnabled = wlanPara[0] == '1';
      final ssid = wlanPara[1];

      final channelVal = wlanPara[2];
      final channel = channelVal == '15'
          ? 'Auto (Ch. ${wlanPara.length > 9 ? wlanPara[9] : "—"})'
          : channelVal;

      final modes = ['', '11b only', '11g only', '11n only', '11bg mixed', '11bgn mixed'];
      final modeIdx = int.tryParse(wlanPara[3]) ?? -1;
      final mode = (modeIdx >= 0 && modeIdx < modes.length) ? modes[modeIdx] : '—';

      final wirelessMac = wlanPara[4];

      final widths = ['', '20MHz', 'Automatic', '40MHz'];
      final widthIdx = int.tryParse(wlanPara[6]) ?? -1;
      final channelWidth = (widthIdx >= 0 && widthIdx < widths.length) ? widths[widthIdx] : '—';

      int rateIdx = -1;
      if (wlanPara.length > 8) {
        final rate8 = int.tryParse(wlanPara[8]);
        if (rate8 != null && rate8 > 0) {
          rateIdx = (rate8 - 1) ~/ 2;
        }
      }
      if (rateIdx < 0 && wlanPara.length > 7) {
        rateIdx = int.tryParse(wlanPara[7]) ?? -1;
      }
      final maxTxRate = (rateIdx >= 0 && rateIdx < rateTable.length)
          ? rateTable[rateIdx]
          : '—';

      final wdsStatus = wlanPara[10] == '0' ? 'Disabled' : 'Enabled';

      return WifiInfoModel(
        ssid: ssid,
        password: wifiPassword,
        securityMode: 'WPA2-PSK',
        channel: channel,
        band: (channelVal == '15' || (int.tryParse(channelVal) ?? 0) <= 14) ? '2.4GHz' : '5GHz',
        enabled: wirelessRadioEnabled,
        mode: mode,
        channelWidth: channelWidth,
        maxTxRate: maxTxRate,
        wirelessMac: wirelessMac,
        wdsStatus: wdsStatus,
        wirelessRadio: wirelessRadioEnabled,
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
      await dio.post<dynamic>(
        _buildUrl(baseUrl, 'WlanSecurityRpm.htm', session),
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
        _buildUrl(baseUrl, 'WlanNetworkRpm.htm', session),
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
        _buildUrl(baseUrl, 'AssignedIpAddrListRpm.htm', session),
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'DHCPDynList');
      final devices = <ConnectedDeviceModel>[];
      int i = 0;
      while (i + 3 < values.length) {
        final hostname = values[i];
        final mac = values[i + 1];
        final ip = values[i + 2];
        if (mac.isEmpty && ip.isEmpty) break;
        devices.add(ConnectedDeviceModel(
          hostname: hostname.isEmpty ? '(unknown)' : hostname,
          macAddress: mac,
          ipAddress: ip,
          connectionType: 'WiFi',
          isOnline: true,
        ));
        i += 4;
      }
      return devices;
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
        _buildUrl(baseUrl, 'SysRebootRpm.htm', session),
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
    debugPrint('[TP_OLD_DBG] getWanInfo() called — baseUrl: $baseUrl, authMethod: ${session.authMethod}, token: ${session.token}, sessionCookie: ${session.sessionCookie}');
    final dio = _buildDio(baseUrl);
    try {
      final url = _buildUrl(baseUrl, 'StatusRpm.htm', session);
      debugPrint('[TP_OLD_DBG] getWanInfo fetching from: $url');
      final response = await dio.get<String>(
        url,
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      debugPrint('[TP_OLD_DBG] getWanInfo response status: ${response.statusCode}');
      debugPrint('[TP_OLD_DBG] getWanInfo response length: ${html.length}');
      debugPrint('[TP_OLD_DBG] getWanInfo response (first 600): ${html.substring(0, html.length.clamp(0, 600))}');

      final statusPara = _parseJsArray(html, 'statusPara');
      final lanPara = _parseJsArray(html, 'lanPara');
      final wanPara = _parseJsArray(html, 'wanPara');
      final statistList = _parseJsArray(html, 'statistList');

      debugPrint('[TP_OLD_DBG] getWanInfo statusPara (count=${statusPara.length}): $statusPara');
      debugPrint('[TP_OLD_DBG] getWanInfo lanPara (count=${lanPara.length}): $lanPara');
      debugPrint('[TP_OLD_DBG] getWanInfo wanPara (count=${wanPara.length}): $wanPara');
      debugPrint('[TP_OLD_DBG] getWanInfo statistList (count=${statistList.length}): $statistList');

      if (wanPara.isEmpty) {
        debugPrint('[TP_OLD_DBG] getWanInfo wanPara EMPTY — throwing');
        throw Exception('No wan data from router');
      }

      final wanIp = (wanPara.length > 2) ? wanPara[2] : '0.0.0.0';
      debugPrint('[TP_OLD_DBG] getWanInfo wanIp parsed as: "$wanIp"');

      final connectionTypes = [
        ' ',
        'Dynamic IP',
        'Static IP',
        'PPPoE',
        'IEEE802.1X + Dynamic IP',
        'IEEE802.1X + Static IP',
        'BigPond Cable',
        'L2TP',
        'PPTP'
      ];
      final wanTypeIdx = (wanPara.length > 3) ? (int.tryParse(wanPara[3]) ?? -1) : -1;
      final connectionType = (wanTypeIdx >= 0 && wanTypeIdx < connectionTypes.length)
          ? connectionTypes[wanTypeIdx]
          : '—';
      debugPrint('[TP_OLD_DBG] getWanInfo wanPara[3]="${wanPara.length > 3 ? wanPara[3] : 'N/A'}" -> wanTypeIdx=$wanTypeIdx -> connectionType="$connectionType"');

      final dnsRaw = (wanPara.length > 11) ? wanPara[11] : '';
      final dnsParts = dnsRaw.split(',').map((s) => s.trim()).toList();
      final dns1 = dnsParts.isNotEmpty ? dnsParts[0] : '';
      final dns2 = dnsParts.length > 1 ? dnsParts[1] : '';
      debugPrint('[TP_OLD_DBG] getWanInfo dnsRaw="$dnsRaw" -> dns1="$dns1", dns2="$dns2"');

      return WanInfoModel(
        wanIp: wanIp,
        gateway: (wanPara.length > 7) ? wanPara[7] : '',
        dns1: dns1,
        dns2: dns2,
        connectionType: connectionType,
        connected: wanIp != '0.0.0.0' && wanIp.isNotEmpty,
        uptime: 'Connected',
        lanMac: (lanPara.isNotEmpty) ? lanPara[0] : '',
        lanIp: (lanPara.length > 1) ? lanPara[1] : '',
        lanSubnetMask: (lanPara.length > 2) ? lanPara[2] : '',
        hardwareVersion: (statusPara.length > 6) ? statusPara[6] : '',
        wanMac: (wanPara.length > 1) ? wanPara[1] : '',
        subnetMask: (wanPara.length > 4) ? wanPara[4] : '',
        bytesReceived: (statistList.isNotEmpty) ? statistList[0] : '',
        bytesSent: (statistList.length > 1) ? statistList[1] : '',
        packetsReceived: (statistList.length > 2) ? statistList[2] : '',
        packetsSent: (statistList.length > 3) ? statistList[3] : '',
      );
    } catch (e) {
      debugPrint('[TP_OLD_DBG] getWanInfo EXCEPTION: $e');
      rethrow;
    }
  }

  @override
  Future<String> getFirmwareVersion(
    String baseUrl,
    SessionModel session,
  ) async {
    debugPrint('[TP_OLD_DBG] getFirmwareVersion() called');
    final dio = _buildDio(baseUrl);
    try {
      final url = _buildUrl(baseUrl, 'StatusRpm.htm', session);
      debugPrint('[TP_OLD_DBG] getFirmwareVersion fetching from: $url');
      final response = await dio.get<String>(
        url,
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final statusPara = _parseJsArray(html, 'statusPara');
      debugPrint('[TP_OLD_DBG] getFirmwareVersion statusPara length: ${statusPara.length}, items: ${statusPara.take(10).toList()}');
      if (statusPara.length > 5) {
        debugPrint('[TP_OLD_DBG] getFirmwareVersion returning: "${statusPara[5]}"');
        return statusPara[5];
      }
      throw Exception('No firmware data from router');
    } catch (e) {
      debugPrint('[TP_OLD_DBG] getFirmwareVersion EXCEPTION: $e');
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

  Options _sessionOptions(SessionModel session) {
    if (session.authMethod == 'form_redirect') {
      final cookie = session.sessionCookie;
      debugPrint('[TP_OLD_DBG] _sessionOptions form_redirect — has sessionCookie: ${cookie != null && cookie.isNotEmpty}');
      return Options(
        headers: {
          if (cookie != null && cookie.isNotEmpty)
            'Cookie': cookie,
          'Referer': session.baseUrl,
        },
        validateStatus: (s) => s != null && s < 600,
      );
    }
    debugPrint('[TP_OLD_DBG] _sessionOptions basic — token present: ${session.token != null}');
    return Options(
      headers: {
        if (session.token != null) ...{
          'Authorization': 'Basic ${session.token}',
          'Cookie': 'Authorization=Basic ${session.token}',
        },
        'Referer': session.baseUrl,
      },
      validateStatus: (s) => s != null && s < 600,
    );
  }

  Map<String, dynamic> _refererHeader(String baseUrl, SessionModel session) {
    final url = _buildUrl(baseUrl, '', session);
    if (session.authMethod == 'form_redirect') {
      final cookie = session.sessionCookie;
      debugPrint('[TP_OLD_DBG] _refererHeader form_redirect — url: $url, hasCookie: ${cookie != null && cookie.isNotEmpty}');
      return {
        'Referer': url,
        if (cookie != null && cookie.isNotEmpty) 'Cookie': cookie,
      };
    }
    debugPrint('[TP_OLD_DBG] _refererHeader basic — url: $url');
    return {
      'Referer': url,
      if (session.token != null) ...{
        'Authorization': 'Basic ${session.token}',
        'Cookie': 'Authorization=Basic ${session.token}',
      },
    };
  }

  String _buildUrl(String baseUrl, String path, SessionModel session) {
    final cleanBaseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    if (session.authMethod == 'form_redirect' &&
        session.token != null &&
        session.token != 'legacy_session' &&
        session.token != 'demo_stok' &&
        !session.token!.contains(':') &&
        session.token!.length < 32) {
      final url = '$cleanBaseUrl/userRpm/${session.token}/$path';
      debugPrint('[TP_OLD_DBG] _buildUrl stok path: $url');
      return url;
    }
    final url = '$cleanBaseUrl/userRpm/$path';
    debugPrint('[TP_OLD_DBG] _buildUrl simple path: $url');
    return url;
  }

  List<String> _parseJsArray(String html, String arrayName) {
    debugPrint('[TP_OLD_DBG] _parseJsArray looking for "$arrayName" in ${html.length} chars');
    final regex = RegExp(
      r'var\s+' + arrayName + r'\s*=\s*(?:new\s+Array\s*\((.*?)\)|\[(.*?)\])\s*;?',
      dotAll: true,
    );
    final match = regex.firstMatch(html);
    if (match == null) {
      debugPrint('[TP_OLD_DBG] _parseJsArray "$arrayName" -> NO MATCH (regex failed)');
      return [];
    }

    var arrayContent = match.group(1) ?? match.group(2) ?? '';
    debugPrint('[TP_OLD_DBG] _parseJsArray "$arrayName" raw content (first 300): ${arrayContent.substring(0, arrayContent.length.clamp(0, 300))}');

    // Strip single-line comments before extracting items
    arrayContent = arrayContent.replaceAll(RegExp(r'//.*'), '');
    debugPrint('[TP_OLD_DBG] _parseJsArray "$arrayName" after comment strip (first 300): ${arrayContent.substring(0, arrayContent.length.clamp(0, 300))}');

    final itemRegex = RegExp(r'"([^"\\]*(?:\\.[^"\\]*)*)"|'
        r"'([^'\\]*(?:\\.[^'\\]*)*)'|"
        r'([0-9a-zA-Z_\.\-\+\:\/]+)');

    final items = <String>[];
    for (final m in itemRegex.allMatches(arrayContent)) {
      final value = m.group(1) ?? m.group(2) ?? m.group(3);
      if (value != null && value.isNotEmpty) {
        items.add(value.trim());
      }
    }
    debugPrint('[TP_OLD_DBG] _parseJsArray "$arrayName" -> ${items.length} items: $items');
    return items;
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
    return devices;
  }

  bool _isNetworkError(DioException e) {
    return e.type != DioExceptionType.badResponse;
  }

  // ---------------------------------------------------------------------------
  // Network Configs (WAN, LAN, MAC Clone)
  // ---------------------------------------------------------------------------

  @override
  Future<WanConfigModel> getWanConfig(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'WanDynamicIpCfgRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final dhcpInf = _parseJsArray(html, 'dhcpInf');
      if (dhcpInf.isEmpty) {
        throw Exception('No wan config data from router');
      }
      final ipAddress = dhcpInf.length > 13 ? dhcpInf[13] : '0.0.0.0';
      final subnetMask = dhcpInf.length > 14 ? dhcpInf[14] : '0.0.0.0';
      final gateway = dhcpInf.length > 15 ? dhcpInf[15] : '0.0.0.0';
      final mtu = dhcpInf.length > 18 ? (int.tryParse(dhcpInf[18]) ?? 1500) : 1500;
      final useStaticDns = dhcpInf.length > 19 ? (dhcpInf[19] == '2' || dhcpInf[19] == '1') : false;
      final primaryDns = dhcpInf.length > 20 ? dhcpInf[20] : '0.0.0.0';
      final secondaryDns = dhcpInf.length > 22 ? dhcpInf[22] : '0.0.0.0';
      final hostName = dhcpInf.length > 26 ? dhcpInf[26] : '';

      return WanConfigModel(
        ipAddress: ipAddress,
        subnetMask: subnetMask,
        gateway: gateway,
        mtu: mtu,
        useStaticDns: useStaticDns,
        primaryDns: primaryDns,
        secondaryDns: secondaryDns,
        hostName: hostName,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveWanConfig(
    String baseUrl,
    SessionModel session,
    WanConfigModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'wan': '0',
        'wantype': '0', // Dynamic IP
        'mtu': config.mtu.toString(),
        'hostName': config.hostName,
        'Save': 'Save',
        if (config.useStaticDns) ...{
          'manual': '2',
          'dnsserver': config.primaryDns,
          'dnsserver2': config.secondaryDns,
        },
      };
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'WanDynamicIpCfgRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save WAN config: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save WAN config: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<LanConfigModel> getLanConfig(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'NetworkCfgRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final lanPara = _parseJsArray(html, 'lanPara');
      if (lanPara.isEmpty) {
        throw Exception('No lan config data from router');
      }

      final macAddress = lanPara.length > 0 ? lanPara[0] : '';
      final ipAddress = lanPara.length > 1 ? lanPara[1] : '';
      final subnetMaskIndex = lanPara.length > 2 ? (int.tryParse(lanPara[2]) ?? 2) : 2;
      final customSubnetMask = lanPara.length > 3 ? lanPara[3] : '255.255.255.0';

      return LanConfigModel(
        macAddress: macAddress,
        ipAddress: ipAddress,
        subnetMaskIndex: subnetMaskIndex,
        customSubnetMask: customSubnetMask,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveLanConfig(
    String baseUrl,
    SessionModel session,
    LanConfigModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'lanip': config.ipAddress,
        'lanmask': config.subnetMaskIndex.toString(),
        'inputMask': config.customSubnetMask,
        'Save': 'Save',
      };
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'NetworkCfgRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save LAN config: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save LAN config: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<MacCloneModel> getMacClone(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'MacCloneCfgRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final macCloneList = _parseJsArray(html, 'macCloneList');
      final macCloneInf = _parseJsArray(html, 'macCloneInf');

      if (macCloneList.isEmpty || macCloneInf.isEmpty) {
        throw Exception('No mac clone data from router');
      }

      final wanMac = macCloneList.length > 0 ? macCloneList[0] : '';
      final factoryMac = macCloneList.length > 1 ? macCloneList[1] : '';
      final pcMac = macCloneInf.length > 1 ? macCloneInf[1] : '';
      final wanPortCount = macCloneInf.length > 0 ? (int.tryParse(macCloneInf[0]) ?? 1) : 1;

      return MacCloneModel(
        wanMac: wanMac,
        factoryMac: factoryMac,
        pcMac: pcMac,
        wanPortCount: wanPortCount,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveMacClone(
    String baseUrl,
    SessionModel session,
    String wanMac,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'mac1': wanMac,
        'wan': '1',
        'Save': 'Save',
      };
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'MacCloneCfgRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save MAC Clone: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save MAC Clone: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Wireless Configs (Settings, Security, MAC Filtering, Advanced, Statistics)
  // ---------------------------------------------------------------------------

  @override
  Future<WirelessSettingsModel> getWirelessSettings(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'WlanNetworkRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final wlanPara = _parseJsArray(html, 'wlanPara');
      if (wlanPara.isEmpty) {
        throw Exception('No wireless settings data from router');
      }

      final ssid = wlanPara.length > 3 ? wlanPara[3] : '';
      final regionIndex = wlanPara.length > 5 ? (int.tryParse(wlanPara[5]) ?? 94) : 94;
      final txPowerIndex = wlanPara.length > 6 ? (int.tryParse(wlanPara[6]) ?? 1) : 1;
      final modeIndex = wlanPara.length > 7 ? (int.tryParse(wlanPara[7]) ?? 5) : 5;
      final channelIndex = wlanPara.length > 10 ? (int.tryParse(wlanPara[10]) ?? 15) : 15;
      final chanWidthIndex = wlanPara.length > 11 ? (int.tryParse(wlanPara[11]) ?? 2) : 2;
      final rateIndex = wlanPara.length > 12 ? (int.tryParse(wlanPara[12]) ?? 71) : 71;
      final broadcastEnabled = wlanPara.length > 15 ? wlanPara[15] == '2' : true;

      return WirelessSettingsModel(
        ssid: ssid,
        regionIndex: regionIndex,
        txPowerIndex: txPowerIndex,
        channelIndex: channelIndex,
        modeIndex: modeIndex,
        chanWidthIndex: chanWidthIndex,
        rateIndex: rateIndex,
        broadcastEnabled: broadcastEnabled,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveWirelessSettings(
    String baseUrl,
    SessionModel session,
    WirelessSettingsModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'ssid1': config.ssid,
        'region': config.regionIndex.toString(),
        'txPower': config.txPowerIndex.toString(),
        'channel': config.channelIndex.toString(),
        'mode': config.modeIndex.toString(),
        'chanWidth': config.chanWidthIndex.toString(),
        'rate': config.rateIndex.toString(),
        if (config.broadcastEnabled) 'broadcast': '2',
        'brlssid': '',
        'brlbssid': '',
        'keytype': '1',
        'wepindex': '1',
        'authtype': '1',
        'keytext': '',
        'encFlags': '0',
        'Save': 'Save',
      };

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'WlanNetworkRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save wireless settings: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save wireless settings: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<WirelessSecurityModel> getWirelessSecurity(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'WlanSecurityRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final wlanPara = _parseJsArray(html, 'wlanPara');
      if (wlanPara.isEmpty) {
        throw Exception('No wireless security data from router');
      }

      final secTypeIndex = wlanPara.length > 2 ? (int.tryParse(wlanPara[2]) ?? 3) : 3;
      final password = wlanPara.length > 9 ? wlanPara[9] : '';
      final pskSecOpt = wlanPara.length > 10 ? (int.tryParse(wlanPara[10]) ?? 3) : 3;
      final pskCipher = wlanPara.length > 13 ? (int.tryParse(wlanPara[13]) ?? 1) : 1;
      final groupKeyUpdatePeriod = wlanPara.length > 11 ? (int.tryParse(wlanPara[11]) ?? 0) : 0;

      return WirelessSecurityModel(
        secTypeIndex: secTypeIndex,
        pskSecOpt: pskSecOpt,
        pskCipher: pskCipher,
        password: password,
        groupKeyUpdatePeriod: groupKeyUpdatePeriod,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveWirelessSecurity(
    String baseUrl,
    SessionModel session,
    WirelessSecurityModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'secType': config.secTypeIndex.toString(),
        'pskSecOpt': config.pskSecOpt.toString(),
        'pskCipher': config.pskCipher.toString(),
        'pskSecret': config.password,
        'interval': config.groupKeyUpdatePeriod.toString(),
        'wepSecOpt': '3',
        'keytype': '1',
        'keynum': '1',
        'key1': '',
        'length1': '0',
        'key2': '',
        'length2': '0',
        'key3': '',
        'length3': '0',
        'key4': '',
        'length4': '0',
        'wpaSecOpt': '3',
        'wpaCipher': '1',
        'radiusIp': '',
        'radiusPort': '1812',
        'radiusSecret': '',
        'intervalWpa': '0',
        'Save': 'Save',
      };

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'WlanSecurityRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save wireless security: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save wireless security: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<WirelessMacFilterModel> getWirelessMacFilter(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'WlanMacFilterRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final wlanFilterPara = _parseJsArray(html, 'wlanFilterPara');
      final wlanFilterList = _parseJsArray(html, 'wlanFilterList');

      if (wlanFilterPara.isEmpty) {
        throw Exception('No wireless mac filter data from router');
      }

      final enabled = wlanFilterPara[0] == '1';
      final ruleIndex = int.tryParse(wlanFilterPara[1]) ?? 1;

      final entries = <MacFilterEntry>[];
      final itemLength = int.tryParse(wlanFilterPara[6]) ?? 5;

      if (wlanFilterList.isNotEmpty && wlanFilterList.length >= itemLength) {
        final count = wlanFilterList.length ~/ itemLength;
        for (var i = 0; i < count; i++) {
          final row = i * itemLength;
          final mac = wlanFilterList[row];
          final entryEnabled = wlanFilterList[row + 1] == '1';
          final desc = wlanFilterList.length > row + 4 ? wlanFilterList[row + 4] : '';
          entries.add(MacFilterEntry(
            macAddress: mac,
            description: desc,
            enabled: entryEnabled,
          ));
        }
      }

      return WirelessMacFilterModel(
        enabled: enabled,
        ruleIndex: ruleIndex,
        entries: entries,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveWirelessMacFilterRule(
    String baseUrl,
    SessionModel session,
    bool enabled,
    int ruleIndex,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'WlanMacFilterRpm.htm', session)}?Page=1&exclusive=$ruleIndex',
        options: _sessionOptions(session),
      );
      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save MAC filter rule: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save MAC filter rule: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<void> addWirelessMacFilterEntry(
    String baseUrl,
    SessionModel session,
    MacFilterEntry entry,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'Mac': entry.macAddress,
        'Desc': entry.description,
        'Type': '1',
        'entryEnabled': entry.enabled ? '1' : '0',
        'Changed': '0',
        'SelIndex': '0',
        'Page': '1',
        'Save': 'Save',
      };

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'WlanMacFilterRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to add MAC filter entry: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to add MAC filter entry: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<void> deleteWirelessMacFilterEntry(
    String baseUrl,
    SessionModel session,
    String macAddress,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final filterModel = await getWirelessMacFilter(baseUrl, session);
      final index = filterModel.entries.indexWhere((e) => e.macAddress.toUpperCase() == macAddress.toUpperCase());
      if (index != -1) {
        final response = await dio.get<String>(
          '${_buildUrl(baseUrl, 'WlanMacFilterRpm.htm', session)}?Del=$index&Page=1',
          options: _sessionOptions(session),
        );
        if (response.statusCode != 200) {
          throw DriverException(message: 'Failed to delete: HTTP ${response.statusCode}', code: 'HTTP_ERROR');
        }
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to delete MAC filter entry: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<WirelessAdvancedModel> getWirelessAdvanced(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'WlanAdvRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final wlanAdv = _parseJsArray(html, 'wlanAdv');
      if (wlanAdv.isEmpty) {
        throw Exception('No wireless advanced data');
      }

      final beaconInterval = wlanAdv.length > 1 ? (int.tryParse(wlanAdv[1]) ?? 100) : 100;
      final rtsThreshold = wlanAdv.length > 2 ? (int.tryParse(wlanAdv[2]) ?? 2346) : 2346;
      final fragmentationThreshold = wlanAdv.length > 3 ? (int.tryParse(wlanAdv[3]) ?? 2346) : 2346;
      final dtimInterval = wlanAdv.length > 4 ? (int.tryParse(wlanAdv[4]) ?? 1) : 1;
      final wmmEnabled = wlanAdv.length > 5 ? wlanAdv[5] == '2' : true;
      final shortGiEnabled = wlanAdv.length > 6 ? wlanAdv[6] == '2' : true;
      final apIsolationEnabled = wlanAdv.length > 7 ? wlanAdv[7] == '2' : false;

      return WirelessAdvancedModel(
        beaconInterval: beaconInterval,
        rtsThreshold: rtsThreshold,
        fragmentationThreshold: fragmentationThreshold,
        dtimInterval: dtimInterval,
        wmmEnabled: wmmEnabled,
        shortGiEnabled: shortGiEnabled,
        apIsolationEnabled: apIsolationEnabled,
      );
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> saveWirelessAdvanced(
    String baseUrl,
    SessionModel session,
    WirelessAdvancedModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final queryParams = {
        'beaconPeriod': config.beaconInterval.toString(),
        'rtsThreshold': config.rtsThreshold.toString(),
        'dtimInterval': config.dtimInterval.toString(),
        if (config.wmmEnabled) 'wmm': '2',
        if (config.shortGiEnabled) 'shortGI': '2',
        if (config.apIsolationEnabled) 'apisolation': '2',
        'Save': 'Save',
      };

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '${_buildUrl(baseUrl, 'WlanAdvRpm.htm', session)}?$queryString',
        options: _sessionOptions(session),
      );

      if (response.statusCode != 200) {
        throw DriverException(
          message: 'Failed to save wireless advanced settings: HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Failed to save wireless advanced settings: ${e.message}',
          code: 'NETWORK_ERROR',
        );
      }
    }
  }

  @override
  Future<List<WirelessStationEntry>> getWirelessStationList(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'WlanStationRpm.htm', session),
        options: _sessionOptions(session),
      );
      final html = response.data ?? '';
      final wlanHostPara = _parseJsArray(html, 'wlanHostPara');
      final hostList = _parseJsArray(html, 'hostList');

      if (wlanHostPara.isEmpty || hostList.isEmpty) {
        throw Exception('No wireless station data');
      }

      final itemLength = int.tryParse(wlanHostPara[4]) ?? 4;
      final count = hostList.length ~/ itemLength;
      final stations = <WirelessStationEntry>[];

      final statusStrings = [
        'STA-AUTH',
        'STA-ASSOC',
        'WPA',
        'WPA-PSK',
        'WPA2',
        'WPA2-PSK',
        '802_1X',
        'STA-JOINED',
        'AP-UP',
        'AP-DOWN',
        'Disconnected'
      ];

      for (var i = 0; i < count; i++) {
        final row = i * itemLength;
        final mac = hostList[row];
        final statusIndex = int.tryParse(hostList[row + 1]) ?? 10;
        final status = (statusIndex >= 0 && statusIndex < statusStrings.length)
            ? statusStrings[statusIndex]
            : 'Joined';
        final sent = int.tryParse(hostList[row + 2]) ?? 0;
        final rec = int.tryParse(hostList[row + 3]) ?? 0;

        stations.add(WirelessStationEntry(
          macAddress: mac,
          status: status,
          packetsSent: sent,
          packetsReceived: rec,
        ));
      }

      return stations;
    } catch (_) {
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // DHCP
  // ---------------------------------------------------------------------------

  @override
  Future<DhcpSettingsModel> getDhcpSettings(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/LanDhcpServerRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'DHCPPara');
      if (values.length >= 8) {
        return DhcpSettingsModel(
          dhcpServerEnabled: (int.tryParse(values[0]) ?? 0) == 1,
          startIp: values[1],
          endIp: values[2],
          leaseDuration: int.tryParse(values[3]) ?? 120,
          gateway: values[4],
          domain: values[5],
          primaryDns: values[6],
          secondaryDns: values[7],
        );
      }
    } catch (_) {}
    return DhcpSettingsModel.defaults();
  }

  @override
  Future<void> saveDhcpSettings(
    String baseUrl,
    SessionModel session,
    DhcpSettingsModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final params = {
        'dhcpserver': config.dhcpServerEnabled ? '1' : '0',
        'ip1': config.startIp,
        'ip2': config.endIp,
        'Lease': config.leaseDuration.toString(),
        'gateway': config.gateway,
        'domain': config.domain,
        'dnsserver': config.primaryDns,
        'dnsserver2': config.secondaryDns,
        'Save': 'Save',
      };
      final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      await dio.get<String>(
        '$baseUrl/userRpm/LanDhcpServerRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<List<DhcpClientEntry>> getDhcpClientList(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/AssignedIpAddrListRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'DHCPDynList');
      // Values come in groups of 4: hostname, mac, ip, expires
      final entries = <DhcpClientEntry>[];
      int i = 0;
      while (i + 3 < values.length) {
        final hostname = values[i];
        final mac = values[i + 1];
        final ip = values[i + 2];
        final expires = values[i + 3];
        if (mac.isEmpty && ip.isEmpty) break;
        entries.add(DhcpClientEntry(
          hostname: hostname.isEmpty ? '(unknown)' : hostname,
          macAddress: mac,
          ipAddress: ip,
          leaseExpires: expires,
        ));
        i += 4;
      }
      if (entries.isNotEmpty) return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<List<DhcpReservationEntry>> getDhcpReservations(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/FixMapCfgRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'dhcpList');
      // Values come in groups of 3: mac, ip, enabled
      final entries = <DhcpReservationEntry>[];
      int i = 0;
      while (i + 2 < values.length) {
        final mac = values[i];
        final ip = values[i + 1];
        final enabled = (int.tryParse(values[i + 2]) ?? 0) == 1;
        if (mac.isEmpty && ip.isEmpty) break;
        entries.add(DhcpReservationEntry(macAddress: mac, ipAddress: ip, enabled: enabled));
        i += 3;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> addDhcpReservation(
    String baseUrl,
    SessionModel session,
    DhcpReservationEntry entry,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final mac = entry.macAddress.replaceAll(':', '-');
      final query =
          'Mac=${Uri.encodeComponent(mac)}&Ip=${Uri.encodeComponent(entry.ipAddress)}'
          '&State=${entry.enabled ? 1 : 0}&Changed=0&SelIndex=0&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/FixMapCfgRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteDhcpReservation(
    String baseUrl,
    SessionModel session,
    String macAddress,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final mac = macAddress.replaceAll(':', '-');
      await dio.get<String>(
        '$baseUrl/userRpm/FixMapCfgRpm.htm?Mac=${Uri.encodeComponent(mac)}&Del=Del&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Forwarding (Virtual Servers, Port Triggering, DMZ, UPnP)
  // ---------------------------------------------------------------------------

  @override
  Future<List<VirtualServerEntry>> getVirtualServers(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/VirtualServerRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'virServerListPara');
      final entries = <VirtualServerEntry>[];
      int i = 0;
      // virServerListPara has groups of 7 elements:
      // ExPortStart, ExPortEnd, InPortStart, InPortEnd, Ip, Protocol (1=ALL, 2=TCP, 3=UDP), State (1=Enabled, 0=Disabled)
      while (i + 6 < values.length) {
        final exStart = values[i];
        final exEnd = values[i + 1];
        final inStart = values[i + 2];
        final inEnd = values[i + 3];
        final ip = values[i + 4];
        final proto = int.tryParse(values[i + 5]) ?? 1;
        final enabled = (int.tryParse(values[i + 6]) ?? 0) == 1;

        if (ip.isEmpty) break;

        final exPort = exStart == exEnd ? exStart : '$exStart-$exEnd';
        final inPort = inStart == inEnd ? inStart : '$inStart-$inEnd';

        entries.add(VirtualServerEntry(
          externalPort: exPort,
          internalPort: inPort,
          ipAddress: ip,
          protocol: proto,
          enabled: enabled,
        ));
        i += 7;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> saveVirtualServer(
    String baseUrl,
    SessionModel session,
    VirtualServerEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      int selIndex = index ?? 0;
      if (index == null) {
        // If index is null, append by finding current list length
        final current = await getVirtualServers(baseUrl, session);
        selIndex = current.length;
      }

      // Parse port ranges
      String exStart = entry.externalPort;
      String exEnd = entry.externalPort;
      if (entry.externalPort.contains('-')) {
        final parts = entry.externalPort.split('-');
        exStart = parts[0];
        exEnd = parts[1];
      }

      String inStart = entry.internalPort;
      String inEnd = entry.internalPort;
      if (entry.internalPort.contains('-')) {
        final parts = entry.internalPort.split('-');
        inStart = parts[0];
        inEnd = parts[1];
      }

      final query = 'ExPort=${Uri.encodeComponent(exStart)}&InPort=${Uri.encodeComponent(inStart)}'
          '&Ip=${Uri.encodeComponent(entry.ipAddress)}&Protocol=${entry.protocol}'
          '&State=${entry.enabled ? 1 : 0}&Commonport=0&Changed=0'
          '&SelIndex=$selIndex&Page=1&Save=Save';

      await dio.get<String>(
        '$baseUrl/userRpm/VirtualServerRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteVirtualServer(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/VirtualServerRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllVirtualServers(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/VirtualServerRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<List<PortTriggerEntry>> getPortTriggers(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/SpecialAppRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'specAppList');
      final entries = <PortTriggerEntry>[];
      int i = 0;
      // specAppList has groups of 5 elements:
      // triggerPort, triggerProtocol (1=ALL, 2=TCP, 3=UDP), incomingPorts, incomingProtocol, State (0=Disabled, 1=Enabled)
      while (i + 4 < values.length) {
        final trPort = values[i];
        final trProto = int.tryParse(values[i + 1]) ?? 1;
        final inPort = values[i + 2];
        final inProto = int.tryParse(values[i + 3]) ?? 1;
        final enabled = (int.tryParse(values[i + 4]) ?? 0) == 1;

        if (trPort.isEmpty) break;

        entries.add(PortTriggerEntry(
          triggerPort: trPort,
          triggerProtocol: trProto,
          incomingPorts: inPort,
          incomingProtocol: inProto,
          enabled: enabled,
        ));
        i += 5;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> savePortTrigger(
    String baseUrl,
    SessionModel session,
    PortTriggerEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      int selIndex = index ?? 0;
      if (index == null) {
        final current = await getPortTriggers(baseUrl, session);
        selIndex = current.length;
      }

      final query = 'trPort=${Uri.encodeComponent(entry.triggerPort)}&trProtocol=${entry.triggerProtocol}'
          '&inPort=${Uri.encodeComponent(entry.incomingPorts)}&inProtocol=${entry.incomingProtocol}'
          '&State=${entry.enabled ? 1 : 0}&Commonapp=0&Changed=0'
          '&SelIndex=$selIndex&Page=1&Save=Save';

      await dio.get<String>(
        '$baseUrl/userRpm/SpecialAppRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deletePortTrigger(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/SpecialAppRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllPortTriggers(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/SpecialAppRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<DmzModel> getDmz(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/DMZRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'DMZInf');
      if (values.length >= 2) {
        return DmzModel(
          enabled: (int.tryParse(values[0]) ?? 0) == 1,
          dmzIp: values[1],
        );
      }
    } catch (_) {}
    return DmzModel.defaults();
  }

  @override
  Future<void> saveDmz(
    String baseUrl,
    SessionModel session,
    DmzModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'enable=${config.enabled ? 1 : 0}&ipAddr=${Uri.encodeComponent(config.dmzIp)}'
          '&netmask=255.255.255.0&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/DMZRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<UpnpModel> getUpnp(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/UpnpCfgRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final paraValues = _parseJsArray(body, 'uPnPPara');
      final listValues = _parseJsArray(body, 'uPnPList');

      bool enabled = true;
      if (paraValues.isNotEmpty) {
        enabled = (int.tryParse(paraValues[0]) ?? 0) == 1;
      }

      final mappings = <UpnpPortEntry>[];
      int i = 0;
      // uPnPList has groups of 6 elements:
      // description, externalPort, protocol (0=TCP, 1=UDP), internalPort, ipAddress, status (0=Disabled, 1=Enabled)
      while (i + 5 < listValues.length) {
        final desc = listValues[i];
        final exPort = listValues[i + 1];
        final protoIdx = int.tryParse(listValues[i + 2]) ?? 0;
        final inPort = listValues[i + 3];
        final ip = listValues[i + 4];
        final statusVal = int.tryParse(listValues[i + 5]) ?? 1;

        if (exPort.isEmpty) break;

        mappings.add(UpnpPortEntry(
          description: desc.isEmpty ? 'N/A' : desc,
          externalPort: exPort,
          protocol: protoIdx == 1 ? 'UDP' : 'TCP',
          internalPort: inPort,
          ipAddress: ip,
          status: statusVal == 0 ? 'Disabled' : 'Enabled',
        ));
        i += 6;
      }
      return UpnpModel(enabled: enabled, portMappings: mappings);
    } catch (_) {}
    return const UpnpModel(enabled: false, portMappings: []);
  }

  @override
  Future<void> setUpnpEnabled(
    String baseUrl,
    SessionModel session,
    bool enabled,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final value = enabled ? 'Enable' : 'Disable';
      await dio.get<String>(
        '$baseUrl/userRpm/UpnpCfgRpm.htm?upnpenb=$value',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Parental Control
  // ---------------------------------------------------------------------------

  @override
  Future<ParentalControlConfig> getParentalControlConfig(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'parent_ctrl_global_cfg_dyn_array');
      if (values.length >= 4) {
        return ParentalControlConfig(
          enabled: (int.tryParse(values[0]) ?? 0) == 1,
          parentMac: values[2],
          managingMac: values[3],
        );
      }
    } catch (_) {}
    return ParentalControlConfig.defaults();
  }

  @override
  Future<void> saveParentalControlConfig(
    String baseUrl,
    SessionModel session,
    ParentalControlConfig config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'ctrl_enable=${config.enabled ? 1 : 0}'
          '&parent_mac_addr=${Uri.encodeComponent(config.parentMac)}&Page=1';
      await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<List<ParentalControlRule>> getParentalControlRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'parent_ctrl_data_param');
      
      final entries = <ParentalControlRule>[];
      int i = 0;
      int ruleIndex = 0;
      // Each group has 5 elements: childMac, urlComment, schedIndex, schedName, enable
      while (i + 4 < values.length) {
        final childMac = values[i];
        final comment = values[i + 1];
        final schedIdx = int.tryParse(values[i + 2]) ?? 255;
        final schedName = values[i + 3];
        final enabled = (int.tryParse(values[i + 4]) ?? 0) == 1;

        if (childMac.isEmpty && comment.isEmpty) break;

        // Fetch detailed URLs for this rule index
        final urls = await _getUrlsForRule(baseUrl, session, ruleIndex);

        entries.add(ParentalControlRule(
          childMac: childMac,
          description: comment,
          scheduleIndex: schedIdx,
          scheduleName: schedName.isEmpty ? 'Permanent' : schedName,
          enabled: enabled,
          urls: urls,
        ));
        i += 5;
        ruleIndex++;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  Future<List<String>> _getUrlsForRule(String baseUrl, SessionModel session, int index) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm?Modify=$index&Page=1',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'parent_ctrl_adv_dyn_array');
      if (values.length >= 17) {
        final urls = <String>[];
        for (int j = 9; j <= 16; j++) {
          final urlVal = values[j];
          if (urlVal.isNotEmpty) {
            urls.add(urlVal);
          }
        }
        return urls;
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> saveParentalControlRule(
    String baseUrl,
    SessionModel session,
    ParentalControlRule rule, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      int selIndex = index ?? 0;
      if (index == null) {
        final current = await getParentalControlRules(baseUrl, session);
        selIndex = current.length;
      }

      final queryParams = {
        'child_mac': rule.childMac,
        'lan_lists': '0',
        'url_comment': rule.description,
      };

      for (int i = 0; i < 8; i++) {
        queryParams['url_$i'] = rule.urls.length > i ? rule.urls[i] : '';
      }

      queryParams.addAll({
        'scheds_lists': rule.scheduleIndex.toString(),
        'enable': rule.enabled ? '1' : '0',
        'Changed': '0',
        'SelIndex': selIndex.toString(),
        'Page': '1',
        'rule_mode': '0',
        'Save': 'Save',
      });

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm?$queryString',
        options: _sessionOptions(session),
      );

      final body = response.data ?? '';
      // Check if response contains an error page (e.g. error code "28002")
      if (body.contains('var errCode = "28002"')) {
        throw const DriverException(
          message: 'The child MAC address cannot be the same as the parent MAC address.',
          code: '28002',
        );
      } else if (body.contains('var errCode =')) {
        // Extract error code if present
        final reg = RegExp(r'var errCode = "(\d+)";');
        final match = reg.firstMatch(body);
        final code = match?.group(1) ?? 'UNKNOWN';
        throw DriverException(
          message: 'Save failed with error code $code.',
          code: code,
        );
      }
    } on DriverException {
      rethrow;
    } catch (_) {}
  }

  @override
  Future<void> deleteParentalControlRule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllParentalControlRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<List<Map<String, String>>> getLanDevicesForParentalControl(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/ParentCtrlRpm.htm?Add=Add&Page=1',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'lan_pc_mac_dyn_array');
      final devices = <Map<String, String>>[];
      int i = 0;
      // lan_pc_mac_dyn_array has pairs: mac, ip/host
      while (i + 1 < values.length) {
        final mac = values[i];
        final name = values[i + 1];
        if (mac.isEmpty) break;
        devices.add({'mac': mac, 'name': name});
        i += 2;
      }
      return devices;
    } catch (_) {}
    return const [];
  }

  // ---------------------------------------------------------------------------
  // Access Control — Schedules
  // ---------------------------------------------------------------------------

  @override
  Future<List<AcScheduleEntry>> getAccessControlSchedules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlTimeSchedRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'timeSchedList');
      // timeSchedList groups of 13: name, Sun, Mon, Tue, Wed, Thu, Fri, Sat, ?, ?, start, end, ?, ?
      final entries = <AcScheduleEntry>[];
      int i = 0;
      while (i + 12 < values.length) {
        final name = values[i];
        if (name.isEmpty) break;
        final dayMask = (int.tryParse(values[i + 1]) ?? 0) << 0 |
            (int.tryParse(values[i + 2]) ?? 0) << 1 |
            (int.tryParse(values[i + 3]) ?? 0) << 2 |
            (int.tryParse(values[i + 4]) ?? 0) << 3 |
            (int.tryParse(values[i + 5]) ?? 0) << 4 |
            (int.tryParse(values[i + 6]) ?? 0) << 5 |
            (int.tryParse(values[i + 7]) ?? 0) << 6;
        final startTime = values[i + 10];
        final endTime = values[i + 11];
        entries.add(AcScheduleEntry(
          name: name,
          dayMask: dayMask,
          startTime: startTime,
          endTime: endTime,
        ));
        i += 13;
      }
      return entries;
    } catch (_) {}

    return const [];
  }

  @override
  Future<void> saveAccessControlSchedule(
    String baseUrl,
    SessionModel session,
    AcScheduleEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final selIndex = index ?? 0;
      final query = 'time_sched_name=${Uri.encodeComponent(entry.name)}'
          '&day_type=${entry.dayMask}'
          '&time_sched_start_time=${entry.startTime}'
          '&time_sched_end_time=${entry.endTime}'
          '&Changed=0&SelIndex=$selIndex&fromAdd=0&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlTimeSchedRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAccessControlSchedule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlTimeSchedRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllAccessControlSchedules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlTimeSchedRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Access Control — Targets
  // ---------------------------------------------------------------------------

  @override
  Future<List<AcTargetEntry>> getAccessControlTargets(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessTargetsRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'access_targets_data_param');
      // groups of 5: type, name, description, "", ?, ?
      final entries = <AcTargetEntry>[];
      int i = 0;
      while (i + 4 < values.length) {
        final type = int.tryParse(values[i]) ?? 1;
        final name = values[i + 1];
        if (name.isEmpty) break;
        final desc = values[i + 2];
        // Parse description like "192.168.0.100/1 - 65535"
        final ipMatch = RegExp(r'^([\d\.]+)(?:\/(\d+))?(?:\s*-\s*(\d+))?').firstMatch(desc);
        final ipStart = ipMatch?.group(1) ?? desc;
        final portStart = int.tryParse(ipMatch?.group(2) ?? '') ?? 1;
        final portEnd = int.tryParse(ipMatch?.group(3) ?? '') ?? 65535;
        entries.add(AcTargetEntry(
          type: type,
          name: name,
          description: desc,
          ipStart: ipStart,
          ipEnd: ipStart,
          portStart: portStart,
          portEnd: portEnd,
        ));
        i += 5;
      }
      return entries;
    } catch (_) {}

    return const [];
  }

  @override
  Future<void> saveAccessControlTarget(
    String baseUrl,
    SessionModel session,
    AcTargetEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final selIndex = index ?? 0;
      final query = 'target_type=1'
          '&targets_lists_name=${Uri.encodeComponent(entry.name)}'
          '&dst_ip_start=${entry.ipStart}'
          '&dst_ip_end=${entry.ipEnd}'
          '&dst_port_start=${entry.portStart}'
          '&dst_port_end=${entry.portEnd}'
          '&proto=${entry.protocol}'
          '&Commonport=0'
          '&url_0=&url_1=&url_2=&url_3='
          '&Changed=0&SelIndex=$selIndex&fromAdd=0&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessTargetsRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAccessControlTarget(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessTargetsRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllAccessControlTargets(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessTargetsRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Access Control — Hosts
  // ---------------------------------------------------------------------------

  @override
  Future<List<AcHostEntry>> getAccessControlHosts(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlHostsListsRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'hosts_lists_data_param');
      // groups of 6: type, name, ipStart, ipEnd, macAddr, ?, ?
      final entries = <AcHostEntry>[];
      int i = 0;
      while (i + 5 < values.length) {
        final type = int.tryParse(values[i]) ?? 1;
        final name = values[i + 1];
        if (name.isEmpty) break;
        final ipStart = values[i + 2];
        final ipEnd = values[i + 3];
        final macAddr = values[i + 4];
        entries.add(AcHostEntry(
          type: type,
          name: name,
          ipStart: ipStart,
          ipEnd: ipEnd,
          macAddress: macAddr,
        ));
        i += 6;
      }
      return entries;
    } catch (_) {}

    return const [];
  }

  @override
  Future<void> saveAccessControlHost(
    String baseUrl,
    SessionModel session,
    AcHostEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final selIndex = index ?? 0;
      final query = 'addr_type=${entry.type}'
          '&hosts_lists_name=${Uri.encodeComponent(entry.name)}'
          '&src_ip_start=${entry.ipStart}'
          '&src_ip_end=${entry.ipEnd}'
          '&mac_addr=${Uri.encodeComponent(entry.macAddress)}'
          '&Changed=0&SelIndex=$selIndex&fromAdd=0&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlHostsListsRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAccessControlHost(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlHostsListsRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllAccessControlHosts(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlHostsListsRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Access Control — Rules
  // ---------------------------------------------------------------------------

  @override
  Future<List<AcRuleEntry>> getAccessControlRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'access_rules_data_param');
      // groups of 8: name, hostIdx, targetIdx, scheduleIdx, hostName, targetName, scheduleName, enabled
      final entries = <AcRuleEntry>[];
      int i = 0;
      while (i + 7 < values.length) {
        final name = values[i];
        if (name.isEmpty) break;
        final hostIdx = int.tryParse(values[i + 1]) ?? 255;
        final targetIdx = int.tryParse(values[i + 2]) ?? 255;
        final schedIdx = int.tryParse(values[i + 3]) ?? 255;
        final hostName = values[i + 4];
        final targetName = values[i + 5];
        final schedName = values[i + 6];
        final enabled = (int.tryParse(values[i + 7]) ?? 0) == 1;
        entries.add(AcRuleEntry(
          name: name,
          hostIndex: hostIdx,
          targetIndex: targetIdx,
          scheduleIndex: schedIdx,
          hostName: hostName,
          targetName: targetName,
          scheduleName: schedName,
          enabled: enabled,
        ));
        i += 8;
      }
      return entries;
    } catch (_) {}

    return const [];
  }

  @override
  Future<void> saveAccessControlRule(
    String baseUrl,
    SessionModel session,
    AcRuleEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final selIndex = index ?? 0;
      final query = 'rule_name=${Uri.encodeComponent(entry.name)}'
          '&hosts_lists=${entry.hostIndex}'
          '&targets_lists=${entry.targetIndex}'
          '&scheds_lists=${entry.scheduleIndex}'
          '&enable=${entry.enabled ? 1 : 0}'
          '&Changed=0&SelIndex=$selIndex&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAccessControlRule(
    String baseUrl,
    SessionModel session,
    int index,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllAccessControlRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> enableAllAccessControlRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm?doAll=EnAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> disableAllAccessControlRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm?doAll=DisAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> setAccessControlGlobalConfig(
    String baseUrl,
    SessionModel session, {
    required bool enableCtrl,
    required int defRule,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/AccessCtrlAccessRulesRpm.htm'
        '?enableCtrl=${enableCtrl ? 1 : 0}&defRule=$defRule&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<List<String>> getAccessControlScheduleNames(String baseUrl, SessionModel session) async {
    final entries = await getAccessControlSchedules(baseUrl, session);
    return entries.map((e) => e.name).toList();
  }

  @override
  Future<List<String>> getAccessControlHostNames(String baseUrl, SessionModel session) async {
    final entries = await getAccessControlHosts(baseUrl, session);
    return entries.map((e) => e.name).toList();
  }

  @override
  Future<List<String>> getAccessControlTargetNames(String baseUrl, SessionModel session) async {
    final entries = await getAccessControlTargets(baseUrl, session);
    return entries.map((e) => e.name).toList();
  }

  // ---------------------------------------------------------------------------
  // Advanced Routing — Static Routing List
  // ---------------------------------------------------------------------------

  @override
  Future<List<StaticRouteEntry>> getStaticRoutes(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/StaticRouteTableRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'routeList');
      // routeList groups of 6: ip, mask, gateway, state(1=enabled), 0, 0
      final entries = <StaticRouteEntry>[];
      int i = 0;
      while (i + 5 < values.length) {
        final ip = values[i];
        if (ip.isEmpty) break;
        final mask = values[i + 1];
        final gateway = values[i + 2];
        final enabled = (int.tryParse(values[i + 3]) ?? 0) == 1;
        entries.add(StaticRouteEntry(ip: ip, mask: mask, gateway: gateway, enabled: enabled));
        i += 6;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> saveStaticRoute(
    String baseUrl,
    SessionModel session,
    StaticRouteEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final selIndex = index ?? 0;
      final query = 'Ip=${Uri.encodeComponent(entry.ip)}'
          '&Mask=${Uri.encodeComponent(entry.mask)}'
          '&Gateway=${Uri.encodeComponent(entry.gateway)}'
          '&State=${entry.enabled ? 1 : 0}'
          '&Changed=0&SelIndex=$selIndex&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/StaticRouteTableRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteStaticRoute(String baseUrl, SessionModel session, int index) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/StaticRouteTableRpm.htm?Del=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllStaticRoutes(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/StaticRouteTableRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> enableAllStaticRoutes(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/StaticRouteTableRpm.htm?doAll=EnAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> disableAllStaticRoutes(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/StaticRouteTableRpm.htm?doAll=DisAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Advanced Routing — System Routing Table (read-only)
  // ---------------------------------------------------------------------------

  @override
  Future<List<SystemRouteEntry>> getSystemRoutes(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/SysRouteTableRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'SysRouteTable');
      // SysRouteTable groups of 6: destination, netmask, gateway, interface, 0, 0
      final entries = <SystemRouteEntry>[];
      int i = 0;
      while (i + 5 < values.length) {
        final destination = values[i];
        if (destination.isEmpty) break;
        final netmask = values[i + 1];
        final gateway = values[i + 2];
        final interface_ = values[i + 3];
        entries.add(SystemRouteEntry(
          destination: destination,
          netmask: netmask,
          gateway: gateway,
          interface_: interface_,
        ));
        i += 6;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  // ---------------------------------------------------------------------------
  // Bandwidth Control — Settings
  // ---------------------------------------------------------------------------

  @override
  Future<BandwidthSettings> getBandwidthSettings(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/QoSCfgRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'QoSCfgPara');
      if (values.length >= 3) {
        return BandwidthSettings(
          enabled: (int.tryParse(values[0]) ?? 0) == 1,
          upBandwidth: int.tryParse(values[1]) ?? 512,
          downBandwidth: int.tryParse(values[2]) ?? 2048,
        );
      }
    } catch (_) {}
    return const BandwidthSettings();
  }

  @override
  Future<void> saveBandwidthSettings(
    String baseUrl,
    SessionModel session,
    BandwidthSettings settings,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'QoSCtrl=${settings.enabled ? 1 : 0}'
          '&userWanType=1'
          '&up_bandWidth=${settings.upBandwidth}'
          '&down_bandWidth=${settings.downBandwidth}'
          '&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/QoSCfgRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Bandwidth Control — Rules
  // ---------------------------------------------------------------------------

  @override
  Future<List<BandwidthRuleEntry>> getBandwidthRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/QoSRuleListRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'QoSRuleListArray');
      // QoSRuleListArray groups of 8:
      // id, desc, ?, maxUp, minUp, maxDown, minDown, protocol
      final entries = <BandwidthRuleEntry>[];
      int i = 0;
      while (i + 7 < values.length) {
        final idStr = values[i];
        final id = int.tryParse(idStr) ?? 0;
        if (id == 0 && values[i + 1].isEmpty) break;
        final desc = values[i + 1];
        // Parse IP range and ports from desc if possible
        final ipPortParts = desc.split(' - ');
        String startIp = '';
        String endIp = '';
        int startPort = 0;
        int endPort = 0;
        // desc format: "192.168.0.100/1 - 65535" or "192.168.0.100 - 192.168.0.200/1 - 65535"
        final slashIdx = desc.indexOf('/');
        if (slashIdx >= 0) {
          final ipPart = desc.substring(0, slashIdx);
          final portPart = desc.substring(slashIdx + 1);
          final portParts = portPart.split(' - ');
          startPort = int.tryParse(portParts[0]) ?? 0;
          endPort = portParts.length > 1 ? int.tryParse(portParts[1]) ?? 0 : startPort;
          final ipParts = ipPart.split(' - ');
          startIp = ipParts[0];
          endIp = ipParts.length > 1 ? ipParts[1] : startIp;
        } else {
          startIp = desc;
          endIp = desc;
        }
        final maxUp = int.tryParse(values[i + 3]) ?? 0;
        final minUp = int.tryParse(values[i + 4]) ?? 0;
        final maxDown = int.tryParse(values[i + 5]) ?? 0;
        final minDown = int.tryParse(values[i + 6]) ?? 0;
        final protocol = int.tryParse(values[i + 7]) ?? 0;
        entries.add(BandwidthRuleEntry(
          id: id,
          startIp: startIp,
          endIp: endIp,
          startPort: startPort,
          endPort: endPort,
          protocol: protocol,
          minUp: minUp,
          maxUp: maxUp,
          minDown: minDown,
          maxDown: maxDown,
          enabled: true,
        ));
        i += 8;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> saveBandwidthRule(
    String baseUrl,
    SessionModel session,
    BandwidthRuleEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final curEditId = index ?? 0;
      final query = 'enable=true'
          '&start_ip_addr=${Uri.encodeComponent(entry.startIp)}'
          '&end_ip_addr=${Uri.encodeComponent(entry.endIp)}'
          '&start_port=${entry.startPort}'
          '&end_port=${entry.endPort}'
          '&protocol=${entry.protocol}'
          '&min_up_band_width=${entry.minUp}'
          '&max_up_band_width=${entry.maxUp}'
          '&min_down_band_width=${entry.minDown}'
          '&max_down_band_width=${entry.maxDown}'
          '&Save=Save&curEditId=$curEditId&Page=1';
      await dio.get<String>(
        '$baseUrl/userRpm/QoSRuleListRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteBandwidthRule(String baseUrl, SessionModel session, int index) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/QoSRuleListRpm.htm?Delete=$index&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllBandwidthRules(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/QoSRuleListRpm.htm?DelAll=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> enableBandwidthRule(
    String baseUrl,
    SessionModel session, {
    required int id,
    required bool enabled,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/QoSRuleListRpm.htm?enable=${enabled ? 1 : 0}&enableId=$id&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // IP & MAC Binding — ARP List
  // ---------------------------------------------------------------------------

  @override
  Future<List<ArpEntry>> getArpList(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingListRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'arpClientListDyn');
      // arpClientListDyn groups of 3: flag, mac, ip
      final entries = <ArpEntry>[];
      int i = 0;
      while (i + 2 < values.length) {
        final flagStr = values[i];
        final flag = int.tryParse(flagStr) ?? -1;
        if (flag < 0) break;
        final mac = values[i + 1];
        final ip = values[i + 2];
        if (mac.isEmpty && ip.isEmpty) break;
        entries.add(ArpEntry(flag: flag, mac: mac, ip: ip));
        i += 3;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> bindArpEntry(String baseUrl, SessionModel session, String ip, String mac) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingListRpm.htm?reserve=1&ip=$ip&mac=$mac&lock=0',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> unbindArpEntry(String baseUrl, SessionModel session, String ip, String mac) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingListRpm.htm?delete=1&ip=$ip&mac=$mac&lock=0',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // IP & MAC Binding — Binding Settings
  // ---------------------------------------------------------------------------

  @override
  Future<List<BindingEntry>> getBindingEntries(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'arpFixmapList');
      // arpFixmapList groups of 3: mac, ip, state(1=enabled)
      final entries = <BindingEntry>[];
      int i = 0;
      while (i + 2 < values.length) {
        final mac = values[i];
        if (mac.isEmpty) break;
        final ip = values[i + 1];
        final enabled = (int.tryParse(values[i + 2]) ?? 0) == 1;
        entries.add(BindingEntry(id: i ~/ 3, mac: mac, ip: ip, enabled: enabled));
        i += 3;
      }
      return entries;
    } catch (_) {}
    return const [];
  }

  @override
  Future<void> saveBindingEntry(
    String baseUrl,
    SessionModel session,
    BindingEntry entry, {
    int? index,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      final selIndex = index ?? 0;
      final query = 'State=${entry.enabled ? 1 : 0}'
          '&Mac=${Uri.encodeComponent(entry.mac)}'
          '&Ip=${Uri.encodeComponent(entry.ip)}'
          '&Changed=0&SelIndex=$selIndex&Page=1&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteBindingEntry(String baseUrl, SessionModel session, int id) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm?Delete=$id&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteAllBindingEntries(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm?doAll=DelAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> enableAllBindingEntries(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm?doAll=EnAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> disableAllBindingEntries(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm?doAll=DisAll&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<void> enableBindingEntry(
    String baseUrl,
    SessionModel session, {
    required int id,
    required bool enabled,
  }) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.get<String>(
        '$baseUrl/userRpm/LanArpBindingRpm.htm?enable=${enabled ? 1 : 0}&enableId=$id&Page=1',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Dynamic DNS
  // ---------------------------------------------------------------------------

  @override
  Future<DdnsConfig> getDdnsConfig(String baseUrl, SessionModel session) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        '$baseUrl/userRpm/DdnsAddRpm.htm',
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'serInf');
      if (values.length >= 9) {
        return DdnsConfig(
          username: values[0],
          password: values[1],
          provider: int.tryParse(values[5]) ?? 3,
          active: (int.tryParse(values[8]) ?? 0) == 1,
        );
      }
    } catch (_) {}
    return const DdnsConfig();
  }

  @override
  Future<void> saveDdnsConfig(
    String baseUrl,
    SessionModel session,
    DdnsConfig config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'provider=${config.provider}'
          '&username=${Uri.encodeComponent(config.username)}'
          '&pwd=${Uri.encodeComponent(config.password)}'
          '&cliUrl=&Save=Save';
      await dio.get<String>(
        '$baseUrl/userRpm/NoipDdnsRpm.htm?$query',
        options: _sessionOptions(session),
      );
    } catch (_) {}
  }

  @override
  Future<TimeModel> getSystemTime(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'DateTimeCfgRpm.htm', session),
        options: _sessionOptions(session),
      );
      final body = response.data ?? '';
      final values = _parseJsArray(body, 'time');
      if (values.length >= 7) {
        return TimeModel(
          year: int.tryParse(values[0]) ?? 2025,
          month: int.tryParse(values[1]) ?? 1,
          day: int.tryParse(values[2]) ?? 1,
          hour: int.tryParse(values[3]) ?? 0,
          minute: int.tryParse(values[4]) ?? 0,
          second: int.tryParse(values[5]) ?? 0,
          timezone: int.tryParse(values[6]) ?? 0,
        );
      }
    } catch (_) {}
    throw Exception('Failed to get system time');
  }

  @override
  Future<void> setSystemTime(
    String baseUrl,
    SessionModel session,
    TimeModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'year=${config.year}&month=${config.month}&day=${config.day}'
          '&hour=${config.hour}&minute=${config.minute}&second=${config.second}'
          '&timezone=${config.timezone}&Save=Save';
      await dio.post<dynamic>(
        _buildUrl(baseUrl, 'DateTimeCfgRpm.htm', session),
        data: query,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<String> getDiagnostics(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'DiagnosticRpm.htm', session),
        options: _sessionOptions(session),
      );
      return response.data ?? '';
    } catch (_) {}
    return '';
  }

  @override
  Future<String> ping(
    String baseUrl,
    SessionModel session,
    String address,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'ping_addr=${Uri.encodeComponent(address)}&doType=ping&sendNum=4&pSize=64&overTime=800&trHops=20';
      final response = await dio.get<String>(
        '$baseUrl/userRpm/PingIframeRpm.htm?$query',
        options: _sessionOptions(session),
      );
      return response.data ?? '';
    } catch (_) {}
    return '';
  }

  @override
  Future<String> traceroute(
    String baseUrl,
    SessionModel session,
    String address,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'ping_addr=${Uri.encodeComponent(address)}&doType=trace&sendNum=4&pSize=64&overTime=800&trHops=20';
      final response = await dio.get<String>(
        '$baseUrl/userRpm/PingIframeRpm.htm?$query',
        options: _sessionOptions(session),
      );
      return response.data ?? '';
    } catch (_) {}
    return '';
  }

  @override
  Future<void> factoryReset(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.post<dynamic>(
        _buildUrl(baseUrl, 'RestoreDefaultCfgRpm.htm', session),
        data: 'Save=Save&confirm=1&noclick=1&noscript=1',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } on DioException catch (e) {
      if (!_isNetworkError(e)) {
        throw DriverException(
          message: 'Factory reset failed: ${e.message}',
          code: 'TPLINK_OLD_FACTORY_RESET_ERROR',
        );
      }
    }
  }

  @override
  Future<String> getFirmwareUpgradeInfo(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'SoftwareUpgradeRpm.htm', session),
        options: _sessionOptions(session),
      );
      return response.data ?? '';
    } catch (_) {}
    return '';
  }

  @override
  Future<void> upgradeFirmware(
    String baseUrl,
    SessionModel session,
    SoftwareUpgradeModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'FWUpload=Upload&url=${config.url}';
      await dio.post<String>(
        _buildUrl(baseUrl, 'SoftwareUpgradeRpm.htm', session),
        data: query,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> backupConfig(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.post<String>(
        _buildUrl(baseUrl, 'BakNRestoreRpm.htm', session),
        data: 'Backup=Backup',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> restoreConfig(
    String baseUrl,
    SessionModel session,
    BackupRestoreModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      await dio.post<dynamic>(
        _buildUrl(baseUrl, 'BakNRestoreRpm.htm', session),
        data: 'Restore=Restore',
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> changeLoginPassword(
    String baseUrl,
    SessionModel session,
    PasswordModel config,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final query = 'Save=Save&username=${Uri.encodeComponent('admin')}'
          '&oldPwd=${Uri.encodeComponent(config.currentPassword)}'
          '&newPwd=${Uri.encodeComponent(config.newPassword)}'
          '&confirmPwd=${Uri.encodeComponent(config.confirmPassword)}';
      await dio.post<dynamic>(
        _buildUrl(baseUrl, 'ChangeLoginPwdRpm.htm', session),
        data: query,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: _refererHeader(baseUrl, session),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> loginDdns(
    String baseUrl,
    SessionModel session,
    DdnsConfig config,
  ) async {}

  @override
  Future<String> getSystemLogs(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'SystemLogRpm.htm', session),
        options: _sessionOptions(session),
      );
      return response.data ?? '';
    } catch (_) {}
    return '';
  }

  @override
  Future<String> getSystemStatistics(
    String baseUrl,
    SessionModel session,
  ) async {
    final dio = _buildDio(baseUrl);
    try {
      final response = await dio.get<String>(
        _buildUrl(baseUrl, 'SystemStatisticRpm.htm', session),
        options: _sessionOptions(session),
      );
      return response.data ?? '';
    } catch (_) {}
    return '';
  }
}
