import 'dart:io';

/// Standard HTTP security headers for API responses.
abstract final class SecurityHeaders {
  static void apply(HttpResponse response) {
    response.headers.set('x-content-type-options', 'nosniff');
    response.headers.set('x-frame-options', 'DENY');
    response.headers.set('referrer-policy', 'strict-origin-when-cross-origin');
    response.headers.set('permissions-policy', 'geolocation=(), microphone=(), camera=()');
    response.headers.set('x-xss-protection', '0');
    response.headers.set('cache-control', 'no-store');
  }
}
