import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/server.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';

/// Spins up an in-memory ERP server for HTTP-level E2E tests.
class ApiTestHarness {
  ApiTestHarness._();

  static ApiTestHarness? _instance;
  late final SchoolErpServer _server;
  late final HttpClient _client;
  int? _port;

  static Future<ApiTestHarness> start() async {
    if (_instance != null) return _instance!;
    final harness = ApiTestHarness._();
    await harness._boot();
    _instance = harness;
    return harness;
  }

  static Future<void> stop() async {
    _instance?._client.close(force: true);
    _instance = null;
  }

  Future<void> _boot() async {
    final env = DotEnv(includePlatformEnvironment: false);
    env.addAll({
      'SERVER_HOST': '127.0.0.1',
      'SERVER_PORT': '0',
      'JWT_SECRET': 'test-jwt-secret-for-e2e-validation-suite-32chars',
      'USE_MYSQL_REPOSITORIES': 'false',
      'TEST_FIXTURES': 'true',
      'STRUCTURED_LOGS': 'false',
      'AUTH_ALLOW_USERID_LOGIN': 'false',
      'ALLOW_LEGACY_PASSWORD_FORMATS': 'false',
    });
    _server = SchoolErpServer.fromEnv(env);
    await _server.start();
    _port = _server.boundPort;
    _client = HttpClient();
  }

  Uri uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse('http://127.0.0.1:$_port$path');
    return query == null ? base : base.replace(queryParameters: query);
  }

  Future<ApiResponse> get(String path, {String? token, Map<String, String>? query}) =>
      _request('GET', path, token: token, query: query);

  Future<ApiResponse> post(String path, {String? token, Map<String, dynamic>? body}) =>
      _request('POST', path, token: token, body: body);

  Future<ApiResponse> patch(String path, {String? token, Map<String, dynamic>? body}) =>
      _request('PATCH', path, token: token, body: body);

  Future<ApiResponse> _request(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final request = await _client.openUrl(method, uri(path, query));
    request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) {
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    Map<String, dynamic>? json;
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map) json = Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return ApiResponse(
      status: response.statusCode,
      body: text,
      json: json,
      requestId: response.headers.value('x-request-id'),
    );
  }

  Future<String> login(String email, {String password = TestFixtures.password, String? mfaCode}) async {
    final res = await post('/api/v1/auth/login', body: {
      'email': email,
      'password': password,
      if (mfaCode != null) 'mfaCode': mfaCode,
    });
    if (res.status != HttpStatus.ok) {
      throw StateError('Login failed for $email: ${res.status} ${res.body}');
    }
    return res.json!['accessToken'] as String;
  }
}

class ApiResponse {
  const ApiResponse({
    required this.status,
    required this.body,
    this.json,
    this.requestId,
  });

  final int status;
  final String body;
  final Map<String, dynamic>? json;
  final String? requestId;
}
