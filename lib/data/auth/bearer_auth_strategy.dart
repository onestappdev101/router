import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:onest_router_solution/data/auth/auth_strategy.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';

/// Authenticates by POSTing credentials and expecting a JSON response
/// containing a Bearer token.
///
/// Tries several common JSON API login endpoint patterns. The token is
/// extracted from fields commonly named `token`, `access_token`, `jwt`,
/// `TokenID`, or `asus_token`.
class BearerAuthStrategy implements AuthStrategy {
  @override
  String get strategyName => 'BearerAuth';

  /// Ordered list of JSON login endpoint paths to probe.
  static const List<String> _loginPaths = [
    '/api/login',
    '/api/v1/login',
    '/api/auth/login',
    '/api/system/user_login',
    '/cgi-bin/luci/;stok=/rpc/data',
    '/login.cgi',
  ];

  /// JSON body field names that may hold the token.
  static const List<String> _tokenFields = [
    'token',
    'access_token',
    'jwt',
    'TokenID',
    'stok',
    'asus_token',
    'SessionID',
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
          data: {
            'username': username,
            'password': password,
            // TP-Link AX style body — ignored by other routers.
            'method': 'do',
            'login': {'username': username, 'password': password},
            // Huawei style.
            'UserName': username,
            'Password': password,
          },
          options: Options(
            contentType: 'application/json',
            validateStatus: (s) => s != null && s < 600,
          ),
        );

        if (response.data is! Map) continue;

        final body = response.data as Map<String, dynamic>;
        String? token;

        for (final field in _tokenFields) {
          final value = body[field];
          if (value is String && value.isNotEmpty) {
            token = value;
            break;
          }
        }

        if (token != null) {
          return AuthResultModel(
            authenticated: true,
            token: token,
            method: AppConstants.authBearer,
          );
        }
      } on DioException catch (_) {
        // Try next path.
        continue;
      }
    }

    return const AuthResultModel(
      authenticated: false,
      method: AppConstants.authBearer,
      error: 'AUTH_FAILED: no token returned from any endpoint',
    );
  }
}
