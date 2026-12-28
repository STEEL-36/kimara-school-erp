import 'package:flutter/foundation.dart';

class AppEnv {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );

  static const _loopbackHosts = {'localhost', '127.0.0.1', '[::1]', '::1'};

  /// Resolved API root for Dio and asset URLs.
  ///
  /// On web, same-origin requests must use [Uri.base.origin] — an empty base URL
  /// breaks Dio's browser adapter so XHR never reaches nginx.
  static String get resolvedApiBaseUrl {
    if (!kIsWeb) {
      return apiBaseUrl.isEmpty ? 'http://127.0.0.1:8080' : apiBaseUrl;
    }

    final pageOrigin = Uri.base.origin;
    if (apiBaseUrl.isEmpty) return pageOrigin;

    final page = Uri.base;
    if (page.port == 8090) return pageOrigin;

    final api = Uri.tryParse(apiBaseUrl);
    if (api == null) return apiBaseUrl;

    final apiOnLoopback = _loopbackHosts.contains(api.host);
    final pageOnLoopback = _loopbackHosts.contains(page.host);
    if (apiOnLoopback && !pageOnLoopback) return pageOrigin;

    return apiBaseUrl;
  }

  /// Absolute or same-origin path for API assets and docs links.
  static String resolveApiPath(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    final base = resolvedApiBaseUrl;
    final trimmed = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return '$trimmed$normalized';
  }
}
