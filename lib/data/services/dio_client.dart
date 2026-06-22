import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:onest_router_solution/core/constants/app_constants.dart';

/// Singleton Dio client for the application.
///
/// Provides a shared [Dio] instance pre-configured with timeouts and a
/// pretty-print logging interceptor (debug builds only).
///
/// Also exposes [createLanDio] which returns a custom [Dio] instance that
/// overrides the SSL certificate validation — needed for LAN routers that
/// serve self-signed certificates.
class DioClient {
  DioClient._();

  static final DioClient _instance = DioClient._();

  /// The singleton accessor.
  static DioClient get instance => _instance;

  late final Dio _dio = _buildDio(AppConstants.defaultBaseUrl);

  /// Shared [Dio] instance using the default base URL from [AppConstants].
  Dio get dio => _dio;

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Dio _buildDio(String baseUrl) {
    final options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout:
          const Duration(seconds: AppConstants.connectionTimeoutSeconds),
      receiveTimeout:
          const Duration(seconds: AppConstants.receiveTimeoutSeconds),
      headers: {
        'Accept': 'application/json, text/html, */*',
        'Content-Type': 'application/json',
      },
    );

    final dio = Dio(options);

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          logPrint: (object) => debugPrint('[DioClient] $object'),
        ),
      );
    }

    return dio;
  }

  // ---------------------------------------------------------------------------
  // LAN router Dio instance
  // ---------------------------------------------------------------------------

  /// Creates a custom [Dio] instance bound to [routerIp] that accepts
  /// self-signed / untrusted certificates.
  ///
  /// **Security note:** The bad-certificate callback unconditionally returns
  /// `true`. This is intentional and acceptable for a private LAN router
  /// administration tool.
  Dio createLanDio(String routerIp, {bool useHttps = false}) {
    final scheme = useHttps ? 'https' : 'http';
    final baseUrl = '$scheme://$routerIp';

    final httpClient = HttpClient();
    httpClient.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    httpClient.connectionTimeout =
        const Duration(seconds: AppConstants.connectionTimeoutSeconds);

    final adapter = IOHttpClientAdapter(
      createHttpClient: () => httpClient,
    );

    final options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout:
          const Duration(seconds: AppConstants.connectionTimeoutSeconds),
      receiveTimeout:
          const Duration(seconds: AppConstants.receiveTimeoutSeconds),
      headers: {
        'Accept': 'application/json, text/html, */*',
      },
      // Allow non-200 status codes so drivers can inspect error responses.
      validateStatus: (status) => status != null && status < 600,
    );

    final dio = Dio(options)..httpClientAdapter = adapter;

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
          logPrint: (object) => debugPrint('[DioClient-LAN] $object'),
        ),
      );
    }

    return dio;
  }
}
