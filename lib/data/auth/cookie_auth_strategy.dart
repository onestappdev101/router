import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:onest_router_solution/data/auth/auth_strategy.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';

/// Authenticates via a form-based login POST and captures the session cookie.
///
/// Attempts a POST to common login endpoints with `username` and `password`
/// form fields. If the server sets a `Set-Cookie` header the cookie string is
/// saved as the session token.
class CookieAuthStrategy implements AuthStrategy {
  @override
  String get strategyName => 'CookieAuth';

  /// Common login endpoint paths to try in order.
  static const List<String> _loginPaths = [
    '/login',
    '/login.cgi',
    '/cgi-bin/login',
    '/admin/login',
    '/userRpm/LoginRpm.htm',
    '/login.html',
  ];

  @override
  Future<AuthResultModel> authenticate(
    Dio dio,
    String baseUrl,
    String username,
    String password,
  ) async {
    for (final path in _loginPaths) {
      try {
        final response = await dio.post<dynamic>(
          '$baseUrl$path',
          data: 'username=$username&password=$password',
          options: Options(
            contentType: 'application/x-www-form-urlencoded',
            followRedirects: false,
            validateStatus: (s) => s != null && s < 600,
          ),
        );

        final statusCode = response.statusCode ?? 0;
        final setCookie = response.headers.value('set-cookie');

        // A redirect (3xx) with a cookie means success.
        final isRedirect = statusCode >= 300 && statusCode < 400;
        final isOk = statusCode == 200;

        if ((isRedirect || isOk) && setCookie != null) {
          // Extract only the cookie name=value part (strip attributes).
          final cookieValue = setCookie.split(';').first.trim();
          return AuthResultModel(
            authenticated: true,
            sessionCookie: cookieValue,
            token: cookieValue,
            method: AppConstants.authCookie,
          );
        }

        if (isOk && (response.data?.toString().contains('logout') == true ||
            response.data?.toString().contains('dashboard') == true)) {
          // Logged in, but no cookie — session might be IP-based.
          return const AuthResultModel(
            authenticated: true,
            method: AppConstants.authCookie,
          );
        }
      } on DioException catch (_) {
        // Try next path.
        continue;
      }
    }

    return const AuthResultModel(
      authenticated: false,
      method: AppConstants.authCookie,
      error: 'AUTH_FAILED: no valid login endpoint found',
    );
  }
}
