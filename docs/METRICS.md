# Prometheus Metrics — School ERP API

## Endpoint

```
GET /metrics
```

- **Auth:** None (expose only on internal networks or behind a reverse-proxy ACL in production).
- **Content-Type:** `text/plain; version=0.0.4` (Prometheus text exposition).
- **Implementation:** `school_erp_server/lib/src/observability/prometheus_metrics.dart`

## Recorded metrics

| Metric | Type | Description |
|--------|------|-------------|
| `erp_http_requests_total` | counter | Total HTTP requests served |
| `erp_http_errors_total` | counter | Responses with status ≥ 500 |
| `erp_login_success_total` | counter | Successful `POST /api/v1/auth/login` |
| `erp_login_failure_total` | counter | Failed login attempts |
| `erp_dashboard_loads_total` | counter | Paths containing `/dashboard` or `command-center` |
| `erp_http_requests_by_path_total{path="..."}` | counter | Requests grouped by normalized path |
| `erp_http_latency_ms_avg` | gauge | Rolling average latency (last 5 000 samples) |
| `erp_http_latency_ms_p95` | gauge | P95 latency (last 5 000 samples) |

Path normalization collapses UUIDs and numeric IDs to `:id` so cardinality stays bounded.

## Scraping

### Prometheus `prometheus.yml`

```yaml
scrape_configs:
  - job_name: school_erp
    metrics_path: /metrics
    static_configs:
      - targets: ['127.0.0.1:8080']
```

### cURL smoke test

```bash
curl -s http://127.0.0.1:8080/metrics | head
```

## Health correlation

Pair metrics with existing health endpoints:

| Endpoint | Purpose |
|----------|---------|
| `GET /health/live` | Process liveness |
| `GET /health/ready` | MySQL connectivity (`checks.mysql`) |

The Flutter **Service health** page (`/ops/health`) surfaces live, ready, and a metrics sample for operators.

## Production recommendations

1. Do not expose `/metrics` on the public internet without IP allowlisting or mTLS.
2. Add Grafana dashboards for login failure spikes and P95 latency.
3. Alert on `erp_http_errors_total` rate and `checks.mysql != ok` from readiness probes.
4. For multi-instance deployments, run one scrape target per API replica.
