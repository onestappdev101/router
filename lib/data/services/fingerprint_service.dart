import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:onest_router_solution/data/models/fingerprint_result_model.dart';
import 'package:onest_router_solution/data/services/dio_client.dart';

/// Implements Phase 3 (Router Fingerprinting) of the RouterHub architecture.
///
/// Fingerprinting strategy (in priority order):
///   1. JSON API probe  → high confidence
///   2. HTML title tag  → medium confidence
///   3. HTTP headers    → medium confidence
///   4. Local signature DB match → low confidence
///   5. Unknown         → none
class FingerprintService {
  FingerprintService({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  final DioClient _dioClient;

  // ---------------------------------------------------------------------------
  // Known signature database
  // ---------------------------------------------------------------------------

  static const Map<String, List<String>> _signatures = {
    AppConstants.brandTpLink: ['TP-LINK', 'tplink', 'Archer'],
    AppConstants.brandHuawei: ['Huawei', 'HG', 'ONT'],
    AppConstants.brandAsus: ['ASUS', 'AsusWRT', 'Merlin'],
    AppConstants.brandOpenwrt: ['OpenWrt', 'LuCI'],
    AppConstants.brandMikrotik: ['MikroTik', 'RouterOS'],
    AppConstants.brandNetgear: ['NETGEAR', 'Netgear'],
  };

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Fingerprints a router at [baseUrl].
  ///
  /// Returns a [FingerprintResultModel] populated with the best-available
  /// brand / model / firmware / confidence information.
  Future<FingerprintResultModel> fingerprint(String baseUrl) async {
    final routerHost = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    final dio = _dioClient.createLanDio(
      routerHost,
      useHttps: baseUrl.startsWith('https'),
    );

    String html = '';
    Map<String, dynamic> responseHeaders = {};
    Map<String, dynamic>? jsonApiData;

    // ── Step 1: Fetch login page ──────────────────────────────────────────────
    try {
      final response = await dio.get<String>(baseUrl);
      html = response.data ?? '';
      responseHeaders = _flattenHeaders(response.headers.map);
    } catch (_) {
      // Unreachable or non-HTML — continue with empty html.
    }

    // ── Step 2: JSON API probe ────────────────────────────────────────────────
    try {
      final apiResponse = await dio.get<dynamic>('$baseUrl/api');
      if (apiResponse.statusCode == 200 && apiResponse.data is Map) {
        jsonApiData = Map<String, dynamic>.from(apiResponse.data as Map);
      }
    } catch (_) {
      // Not available — expected for most routers.
    }

    // ── Step 3: Determine brand & confidence ─────────────────────────────────

    // Priority 1 — JSON API
    if (jsonApiData != null) {
      final brand = _resolveFromJson(jsonApiData);
      if (brand != null) {
        final model = jsonApiData['model'] as String?;
        final firmware = jsonApiData['firmware'] as String? ??
            jsonApiData['version'] as String?;
        final isAx = _isAxSeries(brand, html, model ?? '');
        return FingerprintResultModel(
          brand: brand,
          model: model,
          firmware: firmware,
          confidence: AppConstants.confidenceHigh,
          isAxSeries: isAx,
        );
      }
    }

    // Priority 2 — HTML title
    final htmlBrand = _extractFromHtml(html);
    if (htmlBrand.isNotEmpty && htmlBrand != AppConstants.brandUnknown) {
      final isAx = _isAxSeries(htmlBrand, html, '');
      return FingerprintResultModel(
        brand: htmlBrand,
        confidence: AppConstants.confidenceMedium,
        isAxSeries: isAx,
      );
    }

    // Priority 3 — HTTP headers
    final headerBrand = _extractFromHeaders(responseHeaders);
    if (headerBrand != null) {
      final isAx = _isAxSeries(headerBrand, html, '');
      return FingerprintResultModel(
        brand: headerBrand,
        confidence: AppConstants.confidenceMedium,
        isAxSeries: isAx,
      );
    }

    // Priority 4 — local DB match
    final dbBrand = _matchDatabase(html, responseHeaders);
    if (dbBrand != null) {
      final isAx = _isAxSeries(dbBrand, html, '');
      return FingerprintResultModel(
        brand: dbBrand,
        confidence: AppConstants.confidenceLow,
        isAxSeries: isAx,
      );
    }

    // Priority 5 — unknown
    return const FingerprintResultModel(
      brand: AppConstants.brandUnknown,
      confidence: AppConstants.confidenceNone,
    );
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Attempts to extract a brand key from a JSON API response map.
  String? _resolveFromJson(Map<String, dynamic> json) {
    final raw = (json['brand'] ?? json['manufacturer'] ?? json['vendor'])
        ?.toString()
        .toLowerCase();
    if (raw == null) return null;

    for (final key in _signatures.keys) {
      if (raw.contains(key) || key.contains(raw)) return key;
    }
    return null;
  }

  /// Extracts the brand from the HTML `<title>` tag by matching against the
  /// signature database.
  String _extractFromHtml(String html) {
    final titleMatch =
        RegExp(r'<title[^>]*>(.*?)</title>', caseSensitive: false)
            .firstMatch(html);
    if (titleMatch == null) return AppConstants.brandUnknown;

    final title = titleMatch.group(1) ?? '';

    for (final entry in _signatures.entries) {
      for (final keyword in entry.value) {
        if (title.toLowerCase().contains(keyword.toLowerCase())) {
          return entry.key;
        }
      }
    }
    return AppConstants.brandUnknown;
  }

  /// Checks `Server` and `X-Powered-By` HTTP response headers against the
  /// signature database.
  String? _extractFromHeaders(Map<String, dynamic> headers) {
    final serverHeader =
        headers['server']?.toString() ?? headers['Server']?.toString() ?? '';
    final poweredBy = headers['x-powered-by']?.toString() ??
        headers['X-Powered-By']?.toString() ??
        '';
    final combined = '$serverHeader $poweredBy';

    for (final entry in _signatures.entries) {
      for (final keyword in entry.value) {
        if (combined.toLowerCase().contains(keyword.toLowerCase())) {
          return entry.key;
        }
      }
    }
    return null;
  }

  /// Matches the raw HTML body and headers against all known signatures.
  String? _matchDatabase(String html, Map<String, dynamic> headers) {
    final combined =
        '$html ${headers.values.join(' ')}'.toLowerCase();

    for (final entry in _signatures.entries) {
      for (final keyword in entry.value) {
        if (combined.contains(keyword.toLowerCase())) {
          return entry.key;
        }
      }
    }
    return null;
  }

  /// Returns `true` when the router is a TP-Link AX-series device.
  bool _isAxSeries(String brand, String html, String model) {
    if (brand != AppConstants.brandTpLink) return false;
    return html.contains('AX') ||
        html.contains(' ax') ||
        model.toLowerCase().contains('archer ax');
  }

  /// Flattens Dio's [Map<String, List<String>>] header map into a plain
  /// [Map<String, String>] using the first value for each key.
  Map<String, dynamic> _flattenHeaders(Map<String, List<String>> headers) {
    return headers
        .map((key, values) => MapEntry(key.toLowerCase(), values.join(', ')));
  }
}
