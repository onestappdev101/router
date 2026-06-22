import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:onest_router_solution/data/auth/auth_strategy.dart';
import 'package:onest_router_solution/data/models/auth_result_model.dart';

/// Implements HTTP Digest Authentication (RFC 7616).
///
/// Flow:
///   1. Make an unauthenticated GET to [baseUrl].
///   2. Server responds with 401 and a `WWW-Authenticate: Digest ...` header.
///   3. Parse the `realm`, `nonce`, `qop`, and `opaque` from the header.
///   4. Compute the Digest response hash (MD5-based).
///   5. Resend the request with a correctly formed `Authorization: Digest ...` header.
class DigestAuthStrategy implements AuthStrategy {
  @override
  String get strategyName => 'DigestAuth';

  @override
  Future<AuthResultModel> authenticate(
    Dio dio,
    String baseUrl,
    String username,
    String password,
  ) async {
    try {
      // ── Step 1: probe ──────────────────────────────────────────────────────
      final probe = await dio.get<dynamic>(
        baseUrl,
        options: Options(validateStatus: (s) => s != null && s < 600),
      );

      // If not 401 the server doesn't require Digest — may already be open.
      if ((probe.statusCode ?? 0) != 401) {
        return AuthResultModel(
          authenticated: (probe.statusCode ?? 0) < 400,
          method: AppConstants.authDigest,
          error: (probe.statusCode ?? 0) >= 400
              ? 'AUTH_FAILED: HTTP ${probe.statusCode}'
              : null,
        );
      }

      final wwwAuth = probe.headers.value('www-authenticate') ?? '';

      if (!wwwAuth.toLowerCase().startsWith('digest')) {
        return const AuthResultModel(
          authenticated: false,
          method: AppConstants.authDigest,
          error: 'NOT_DIGEST_CHALLENGE',
        );
      }

      // ── Step 2: parse challenge ────────────────────────────────────────────
      final realm = _extractDirective(wwwAuth, 'realm') ?? '';
      final nonce = _extractDirective(wwwAuth, 'nonce') ?? '';
      final qop = _extractDirective(wwwAuth, 'qop');
      final opaque = _extractDirective(wwwAuth, 'opaque');
      final algorithm = _extractDirective(wwwAuth, 'algorithm') ?? 'MD5';

      // ── Step 3: compute digest ─────────────────────────────────────────────
      final uri = Uri.parse(baseUrl).path.isEmpty ? '/' : Uri.parse(baseUrl).path;
      final ha1 = _md5('$username:$realm:$password');
      final ha2 = _md5('GET:$uri');

      String digestResponse;
      String? cnonce;
      String? nc;

      if (qop != null && (qop.contains('auth') || qop.contains('auth-int'))) {
        cnonce = _randomHex(8);
        nc = '00000001';
        digestResponse = _md5('$ha1:$nonce:$nc:$cnonce:auth:$ha2');
      } else {
        digestResponse = _md5('$ha1:$nonce:$ha2');
      }

      // ── Step 4: build Authorization header ────────────────────────────────
      final authHeader = StringBuffer('Digest ')
        ..write('username="${_escape(username)}", ')
        ..write('realm="${_escape(realm)}", ')
        ..write('nonce="${_escape(nonce)}", ')
        ..write('uri="${_escape(uri)}", ')
        ..write('algorithm=$algorithm, ')
        ..write('response="$digestResponse"');

      if (qop != null) authHeader.write(', qop=auth');
      if (cnonce != null) authHeader.write(', cnonce="$cnonce"');
      if (nc != null) authHeader.write(', nc=$nc');
      if (opaque != null) authHeader.write(', opaque="${_escape(opaque)}"');

      // ── Step 5: authenticated request ──────────────────────────────────────
      final authResponse = await dio.get<dynamic>(
        baseUrl,
        options: Options(
          headers: {'Authorization': authHeader.toString()},
          validateStatus: (s) => s != null && s < 600,
        ),
      );

      final status = authResponse.statusCode ?? 0;
      final authenticated = status != 401 && status < 400;

      return AuthResultModel(
        authenticated: authenticated,
        token: authenticated ? authHeader.toString() : null,
        method: AppConstants.authDigest,
        error: authenticated ? null : 'AUTH_FAILED: HTTP $status',
      );
    } on DioException catch (e) {
      return AuthResultModel(
        authenticated: false,
        method: AppConstants.authDigest,
        error: 'NETWORK_ERROR: ${e.message}',
      );
    } catch (e) {
      return AuthResultModel(
        authenticated: false,
        method: AppConstants.authDigest,
        error: 'UNKNOWN_ERROR: $e',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  String _md5(String input) {
    return md5.convert(utf8.encode(input)).toString();
  }

  String _randomHex(int length) {
    final rng = Random.secure();
    final values = List<int>.generate(length, (_) => rng.nextInt(256));
    return values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  String? _extractDirective(String header, String key) {
    final pattern = RegExp('$key="?([^",]+)"?', caseSensitive: false);
    return pattern.firstMatch(header)?.group(1);
  }

  String _escape(String value) => value.replaceAll('"', '\\"');
}
