/// In-process Prometheus-style metrics (text exposition format).
class PrometheusMetrics {
  PrometheusMetrics._();
  static final instance = PrometheusMetrics._();

  int httpRequestsTotal = 0;
  int httpErrorsTotal = 0;
  int loginSuccessTotal = 0;
  int loginFailureTotal = 0;
  int dashboardLoadsTotal = 0;
  final Map<String, int> _pathCounts = {};
  final List<int> _latenciesMs = [];

  void recordRequest({required String path, required int statusCode, required int durationMs}) {
    httpRequestsTotal++;
    if (statusCode >= 500) httpErrorsTotal++;
    final bucket = _normalizePath(path);
    _pathCounts[bucket] = (_pathCounts[bucket] ?? 0) + 1;
    _latenciesMs.add(durationMs);
    if (_latenciesMs.length > 5000) {
      _latenciesMs.removeRange(0, _latenciesMs.length - 5000);
    }
    if (path.contains('/dashboard') || path.contains('command-center')) {
      dashboardLoadsTotal++;
    }
    if (path == '/api/v1/auth/login') {
      if (statusCode >= 200 && statusCode < 300) {
        loginSuccessTotal++;
      } else {
        loginFailureTotal++;
      }
    }
  }

  String exposition() {
    final buf = StringBuffer();
    void counter(String name, String help, int value) {
      buf.writeln('# HELP $name $help');
      buf.writeln('# TYPE $name counter');
      buf.writeln('$name $value');
    }

    counter('erp_http_requests_total', 'Total HTTP requests', httpRequestsTotal);
    counter('erp_http_errors_total', 'Total HTTP 5xx responses', httpErrorsTotal);
    counter('erp_login_success_total', 'Successful logins', loginSuccessTotal);
    counter('erp_login_failure_total', 'Failed logins', loginFailureTotal);
    counter('erp_dashboard_loads_total', 'Dashboard API loads', dashboardLoadsTotal);

    buf.writeln('# HELP erp_http_requests_by_path_total Requests by normalized path');
    buf.writeln('# TYPE erp_http_requests_by_path_total counter');
    for (final e in _pathCounts.entries) {
      buf.writeln('erp_http_requests_by_path_total{path="${e.key}"} ${e.value}');
    }

    if (_latenciesMs.isNotEmpty) {
      final sorted = List<int>.from(_latenciesMs)..sort();
      final p95 = sorted[(sorted.length * 0.95).floor().clamp(0, sorted.length - 1)];
      final avg = sorted.reduce((a, b) => a + b) / sorted.length;
      buf.writeln('# HELP erp_http_latency_ms_avg Average HTTP latency ms');
      buf.writeln('# TYPE erp_http_latency_ms_avg gauge');
      buf.writeln('erp_http_latency_ms_avg ${avg.toStringAsFixed(1)}');
      buf.writeln('# HELP erp_http_latency_ms_p95 P95 HTTP latency ms');
      buf.writeln('# TYPE erp_http_latency_ms_p95 gauge');
      buf.writeln('erp_http_latency_ms_p95 $p95');
    }

    return buf.toString();
  }

  String _normalizePath(String path) {
    if (path.startsWith('/api/v1/students/')) return '/api/v1/students/:id';
    if (path.startsWith('/api/v1/workflow/')) return '/api/v1/workflow/*';
    if (path.startsWith('/api/v1/communication-center/')) return '/api/v1/communication-center/*';
    return path;
  }
}
