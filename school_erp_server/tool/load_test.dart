// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Simple load generator for ERP API throughput measurement.
/// Usage: dart run tool/load_test.dart --base http://127.0.0.1:8080 --users 100 --path /health/live
Future<void> main(List<String> args) async {
  final base = _arg(args, '--base') ?? 'http://127.0.0.1:8080';
  final users = int.tryParse(_arg(args, '--users') ?? '100') ?? 100;
  final path = _arg(args, '--path') ?? '/health/live';
  final durationSec = int.tryParse(_arg(args, '--seconds') ?? '10') ?? 10;

  final uri = Uri.parse('$base$path');
  final client = HttpClient();
  final end = DateTime.now().add(Duration(seconds: durationSec));
  var ok = 0;
  var fail = 0;
  final latencies = <int>[];

  Future<void> worker() async {
    while (DateTime.now().isBefore(end)) {
      final sw = Stopwatch()..start();
      try {
        final req = await client.getUrl(uri);
        final res = await req.close();
        await res.drain();
        sw.stop();
        latencies.add(sw.elapsedMilliseconds);
        if (res.statusCode >= 200 && res.statusCode < 300) {
          ok++;
        } else {
          fail++;
        }
      } catch (_) {
        fail++;
      }
    }
  }

  print('Load test: $users workers, $durationSec s, $uri');
  final workers = List.generate(users, (_) => worker());
  await Future.wait(workers);
  client.close(force: true);

  latencies.sort();
  final p95 = latencies.isEmpty ? 0 : latencies[(latencies.length * 0.95).floor().clamp(0, latencies.length - 1)];
  final avg = latencies.isEmpty ? 0 : latencies.reduce((a, b) => a + b) / latencies.length;

  final report = {
    'target': uri.toString(),
    'concurrentUsers': users,
    'durationSeconds': durationSec,
    'success': ok,
    'failed': fail,
    'throughputRps': (ok + fail) / durationSec,
    'latencyMs': {'avg': avg.round(), 'p95': p95},
    'timestamp': DateTime.now().toUtc().toIso8601String(),
  };
  print(jsonEncode(report));
}

String? _arg(List<String> args, String name) {
  final i = args.indexOf(name);
  if (i < 0 || i + 1 >= args.length) return null;
  return args[i + 1];
}
