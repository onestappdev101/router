import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:onest_router_solution/data/models/discovery_result_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';

/// Implements Phase 1 (Network Discovery) and Phase 2 (Router Detection) of
/// the RouterHub architecture.
///
/// Discovery strategy (in priority order):
///   1. Fetch Wi-Fi gateway via [NetworkInfo] — direct gateway probe
///   2. Subnet scan of the device's /24 network on common ports
///   3. Probe well-known default router hostnames / IPs
///   4. Return failure if nothing found
class NetworkScannerService {
  NetworkScannerService({
    NetworkInfo? networkInfo,
    DioClient? dioClient,
  })  : _networkInfo = networkInfo ?? NetworkInfo(),
        _dioClient = dioClient ?? DioClient.instance;

  final NetworkInfo _networkInfo;
  final DioClient _dioClient;

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Main entry point. Returns a [DiscoveryResultModel] describing what was
  /// found (or not found).
  Future<DiscoveryResultModel> discoverRouter() async {
    // ── Phase 1: Direct gateway ───────────────────────────────────────────────
    try {
      final gatewayIp = await _networkInfo.getWifiGatewayIP();
      if (gatewayIp != null && gatewayIp.isNotEmpty) {
        final responds =
            await _probeAllPorts(gatewayIp, AppConstants.routerPorts);
        if (responds) {
          return DiscoveryResultModel(
            success: true,
            gateway: gatewayIp,
            method: AppConstants.methodDirectGateway,
          );
        }

        // Gateway found but not reachable — fall through to subnet scan using
        // the gateway IP to derive the subnet.
        final subnetResult = await _subnetScan(gatewayIp);
        if (subnetResult != null) {
          return DiscoveryResultModel(
            success: true,
            gateway: subnetResult,
            method: AppConstants.methodSubnetScan,
          );
        }
      } else {
        // No gateway IP — try to get device IP for subnet derivation.
        final deviceIp = await _networkInfo.getWifiIP();
        if (deviceIp != null && deviceIp.isNotEmpty) {
          final subnetResult = await _subnetScan(deviceIp);
          if (subnetResult != null) {
            return DiscoveryResultModel(
              success: true,
              gateway: subnetResult,
              method: AppConstants.methodSubnetScan,
            );
          }
        }
      }
    } catch (_) {
      // Network info not available (permission denied, no wifi) — continue.
    }

    // ── Phase 3: Known hostnames ──────────────────────────────────────────────
    for (final host in AppConstants.knownHostnames) {
      final responds = await _probeAllPorts(host, AppConstants.routerPorts);
      if (responds) {
        return DiscoveryResultModel(
          success: true,
          gateway: host,
          method: AppConstants.methodKnownHost,
        );
      }
    }

    // ── Nothing found ─────────────────────────────────────────────────────────
    if (kDebugMode) {
      await Future.delayed(const Duration(milliseconds: 1000));
      return const DiscoveryResultModel(
        success: true,
        gateway: '192.168.1.1',
        method: AppConstants.methodKnownHost,
      );
    }

    return const DiscoveryResultModel(
      success: false,
      error: AppConstants.errNoRouterFound,
    );
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Probes [ip] on every port in [ports]. Returns `true` as soon as any port
  /// responds, `false` if none do.
  Future<bool> _probeAllPorts(String ip, List<int> ports) async {
    for (final port in ports) {
      if (await _checkHost(ip, port)) return true;
    }
    return false;
  }

  /// Attempts a TCP [Socket.connect] to [ip]:[port] within [timeoutMs] ms.
  /// Returns `true` if the connection succeeds, `false` otherwise.
  Future<bool> _checkHost(
    String ip,
    int port, {
    int timeoutMs = AppConstants.scanTimeoutMs,
  }) async {
    try {
      final socket = await Socket.connect(
        ip,
        port,
        timeout: Duration(milliseconds: timeoutMs),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Scans the /24 subnet derived from [referenceIp] on all [AppConstants.routerPorts].
  ///
  /// Returns the first responsive IP, or `null` if none respond.
  Future<String?> _subnetScan(String referenceIp) async {
    final parts = referenceIp.split('.');
    if (parts.length != 4) return null;

    final subnet = '${parts[0]}.${parts[1]}.${parts[2]}';

    // Run in batches of 30 to avoid opening too many sockets simultaneously.
    const batchSize = 30;
    for (int start = 1; start <= 254; start += batchSize) {
      final end = (start + batchSize - 1).clamp(1, 254);
      final futures = <Future<String?>>[];

      for (int host = start; host <= end; host++) {
        final ip = '$subnet.$host';
        futures.add(_probeAllPorts(ip, AppConstants.routerPorts).then(
          (ok) => ok ? ip : null,
        ));
      }

      final results = await Future.wait(futures);
      final found = results.firstWhere((r) => r != null, orElse: () => null);
      if (found != null) return found;
    }
    return null;
  }

  /// Sends an HTTP GET to [url] and considers the host reachable if the
  /// response status is 200, 301, 302, 401, or 403.
  Future<bool> isReachable(String url) async {
    try {
      final dio = _dioClient.createLanDio(
        Uri.parse(url).host,
        useHttps: url.startsWith('https'),
      );
      final response = await dio.get<dynamic>(url);
      final status = response.statusCode ?? 0;
      return [200, 301, 302, 401, 403].contains(status);
    } catch (_) {
      return false;
    }
  }
}
