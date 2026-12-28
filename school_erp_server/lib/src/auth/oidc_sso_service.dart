import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';

typedef OidcHttpSender = Future<({int statusCode, String body})> Function({
  required String method,
  required Uri uri,
  required Map<String, String> headers,
  String? body,
});

/// OpenID Connect (OIDC) SSO configuration, authorize URL builder, and code exchange.
class OidcSsoService {
  OidcSsoService(this._env, {OidcHttpSender? sender}) : _sender = sender ?? _defaultSender;

  final DotEnv _env;
  final OidcHttpSender _sender;

  bool get isEnabled =>
      (_env['OIDC_ENABLED'] ?? 'false').toLowerCase() == 'true' &&
      clientId.isNotEmpty &&
      authorizeEndpoint.isNotEmpty &&
      tokenEndpoint.isNotEmpty;

  String get providerName => (_env['OIDC_PROVIDER_NAME'] ?? 'Enterprise SSO').trim();
  String get clientId => (_env['OIDC_CLIENT_ID'] ?? '').trim();
  String get clientSecret => (_env['OIDC_CLIENT_SECRET'] ?? '').trim();
  String get authorizeEndpoint => (_env['OIDC_AUTHORIZE_URL'] ?? '').trim();
  String get tokenEndpoint => (_env['OIDC_TOKEN_URL'] ?? '').trim();
  String get userInfoEndpoint => (_env['OIDC_USERINFO_URL'] ?? '').trim();
  String get defaultRedirectUri => (_env['OIDC_REDIRECT_URI'] ?? '').trim();
  String get scopes => (_env['OIDC_SCOPES'] ?? 'openid profile email').trim();

  Map<String, dynamic> publicConfig({String? state, String? redirectUri}) {
    final redirect = (redirectUri ?? defaultRedirectUri).trim();
    String? authorizeUrl;
    if (isEnabled) {
      final base = Uri.parse(authorizeEndpoint);
      authorizeUrl = base.replace(
        queryParameters: {
          ...base.queryParameters,
          'response_type': 'code',
          'client_id': clientId,
          'scope': scopes,
          if (redirect.isNotEmpty) 'redirect_uri': redirect,
          if (state != null && state.isNotEmpty) 'state': state,
        },
      ).toString();
    }
    return {
      'enabled': isEnabled,
      'providerName': providerName,
      if (authorizeUrl != null) 'authorizeUrl': authorizeUrl,
      if (redirect.isNotEmpty) 'redirectUri': redirect,
    };
  }

  Future<({String? email, String? name, String? error})> exchangeCode({
    required String code,
    String? redirectUri,
  }) async {
    if (!isEnabled) {
      return (email: null, name: null, error: 'OIDC SSO is not enabled');
    }
    final redirect = (redirectUri ?? defaultRedirectUri).trim();
    final form = <String, String>{
      'grant_type': 'authorization_code',
      'code': code,
      'client_id': clientId,
      if (clientSecret.isNotEmpty) 'client_secret': clientSecret,
      if (redirect.isNotEmpty) 'redirect_uri': redirect,
    };
    final encodedBody = form.entries
        .map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');

    final tokenRes = await _sender(
      method: 'POST',
      uri: Uri.parse(tokenEndpoint),
      headers: {'content-type': 'application/x-www-form-urlencoded'},
      body: encodedBody,
    );
    if (tokenRes.statusCode >= 400) {
      return (email: null, name: null, error: 'SSO token exchange failed (${tokenRes.statusCode})');
    }
    final tokenJson = jsonDecode(tokenRes.body) as Map<String, dynamic>;
    final idToken = tokenJson['id_token']?.toString() ?? '';
    if (idToken.isNotEmpty) {
      final claims = decodeJwtPayload(idToken);
      final email = claims?['email']?.toString().trim();
      if (email != null && email.isNotEmpty) {
        return (email: email, name: claims?['name']?.toString(), error: null);
      }
    }

    final accessToken = tokenJson['access_token']?.toString() ?? '';
    if (accessToken.isNotEmpty && userInfoEndpoint.isNotEmpty) {
      final userRes = await _sender(
        method: 'GET',
        uri: Uri.parse(userInfoEndpoint),
        headers: {'authorization': 'Bearer $accessToken'},
      );
      if (userRes.statusCode < 400) {
        final info = jsonDecode(userRes.body) as Map<String, dynamic>;
        final email = info['email']?.toString().trim();
        if (email != null && email.isNotEmpty) {
          return (email: email, name: info['name']?.toString(), error: null);
        }
      }
    }
    return (email: null, name: null, error: 'OIDC response did not include an email claim');
  }

  static Map<String, dynamic>? decodeJwtPayload(String jwt) {
    final parts = jwt.split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded);
      return map is Map<String, dynamic> ? map : null;
    } catch (_) {
      return null;
    }
  }

  static Future<({int statusCode, String body})> _defaultSender({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
  }) async {
    final client = HttpClient();
    try {
      final req = await client.openUrl(method, uri);
      headers.forEach(req.headers.set);
      if (body != null && body.isNotEmpty) req.write(body);
      final res = await req.close();
      final text = await utf8.decoder.bind(res).join();
      return (statusCode: res.statusCode, body: text);
    } finally {
      client.close(force: true);
    }
  }
}
