import 'dart:io';

import 'package:school_erp_server/src/http/rate_limit_middleware.dart';
import 'package:test/test.dart';

void main() {
  setUp(() => configureRateLimiters());

  test('in-memory rate limiter blocks after max attempts', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final limiter = RateLimitMiddleware(maxAttempts: 2, windowSeconds: 60);
    final results = <bool>[];

    server.listen((request) async {
      results.add(await limiter.allow(request, bucket: 'unit-test'));
      request.response.statusCode = HttpStatus.ok;
      await request.response.close();
    });

    final client = HttpClient();
    try {
      for (var i = 0; i < 3; i++) {
        final request = await client.openUrl('GET', Uri.parse('http://127.0.0.1:${server.port}/'));
        final response = await request.close();
        await response.drain();
      }
    } finally {
      await server.close(force: true);
      client.close(force: true);
    }

    expect(results, [true, true, false]);
  });
}
