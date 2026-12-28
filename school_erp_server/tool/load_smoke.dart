import 'dart:async';
import 'dart:io';

/// Pre-production load & security-header smoke check against a running server.
/// Usage: dart run tool/load_smoke.dart [baseUrl] [concurrency] [requestsPerWorker]
Future<void> main(List<String> args) async {
  final baseUrl = args.isNotEmpty ? args[0] : 'http://127.0.0.1:8090';
  final concurrency = args.length > 1 ? int.parse(args[1]) : 25;
  final perWorker = args.length > 2 ? int.parse(args[2]) : 20;

  final client = HttpClient()..maxConnectionsPerHost = concurrency + 10;

  // 1. Check security headers + readiness
  final readyReq = await client.getUrl(Uri.parse('$baseUrl/health/ready'));
  final readyResp = await readyReq.close();
  await readyResp.drain<void>();
  if (readyResp.statusCode != 200) {
    stderr.writeln('Readiness failed: ${readyResp.statusCode}');
    exit(1);
  }
  final requiredHeaders = [
    'x-content-type-options',
    'x-frame-options',
    'referrer-policy',
  ];
  for (final h in requiredHeaders) {
    if ((readyResp.headers.value(h) ?? '').isEmpty) {
      stderr.writeln('Missing required security header: $h');
      exit(1);
    }
  }

  // 2. Concurrent latency & error-rate check on /health/live + /api/v1/auth/sso/config
  final sw = Stopwatch()..start();
  final latenciesMs = <int>[];
  var failures = 0;

  await Future.wait(
    List.generate(concurrency, (w) async {
      for (var i = 0; i < perWorker; i++) {
        final reqSw = Stopwatch()..start();
        try {
          final path = i.isEven ? '/health/live' : '/api/v1/auth/sso/config';
          final r = await client.getUrl(Uri.parse('$baseUrl$path'));
          final resp = await r.close();
          await resp.drain<void>();
          reqSw.stop();
          latenciesMs.add(reqSw.elapsedMilliseconds);
          if (resp.statusCode >= 500 || resp.statusCode == 404) failures++;
        } catch (_) {
          failures++;
        }
      }
    }),
  );

  sw.stop();
  client.close(force: true);
  latenciesMs.sort();
  final total = concurrency * perWorker;
  final p95 = latenciesMs.isEmpty
      ? 0
      : latenciesMs[(latenciesMs.length * 0.95).floor().clamp(0, latenciesMs.length - 1)];
  final rps = (total / (sw.elapsedMilliseconds / 1000)).toStringAsFixed(1);

  stdout.writeln(
    'Load smoke: total=$total concurrency=$concurrency failures=$failures elapsedMs=${sw.elapsedMilliseconds} rps=$rps p95Ms=$p95',
  );
  if (failures > 0) exit(1);
}
