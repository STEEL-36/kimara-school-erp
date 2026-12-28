import 'dart:io';

/// CORS for Flutter web — explicit allow-list; no wildcard in production.
abstract final class CorsSupport {
  static const _allowHeaders =
      'Origin, Content-Type, Accept, Authorization, x-user-id, x-role, x-user-role, x-school-id';

  static void apply(HttpRequest request, HttpResponse response, {List<String> allowedOrigins = const []}) {
    final origin = request.headers.value('origin');
    if (origin != null && _isAllowedOrigin(origin, allowedOrigins)) {
      response.headers.set('access-control-allow-origin', origin);
      response.headers.add('vary', 'Origin');
    }
    response.headers.set('access-control-allow-methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
    response.headers.set('access-control-allow-headers', _allowHeaders);
    response.headers.set('access-control-max-age', '86400');
  }

  static bool isPreflight(HttpRequest request) {
    return request.method.toUpperCase() == 'OPTIONS' &&
        request.headers.value('access-control-request-method') != null;
  }

  static bool _isAllowedOrigin(String origin, List<String> allowedOrigins) {
    if (allowedOrigins.isNotEmpty) {
      return allowedOrigins.contains(origin);
    }
    final uri = Uri.tryParse(origin);
    if (uri == null) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    return host == 'localhost' || host == '127.0.0.1' || host == '[::1]';
  }
}
