# Dello School ERP — Production Deployment

See [PRODUCTION_100.md](PRODUCTION_100.md) for the sprint completion checklist.

## Prerequisites

- MySQL 8+ with schema from `school_erp_server/sql/init.sql` and migrations `002`–`022` applied in order
- Dart SDK 3.x (server)
- Flutter stable (web/mobile clients)

## Environment (server)

| Variable | Required | Description |
|----------|----------|-------------|
| `USE_MYSQL_REPOSITORIES` | Yes (prod) | Set `true` for MySQL persistence |
| `JWT_SECRET` | Yes | Strong random secret (32+ bytes) |
| `AUTH_ALLOW_USERID_LOGIN` | No | Set `false` in production |
| `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` | Yes | MySQL connection |
| `SERVER_HOST`, `SERVER_PORT` | No | Default `0.0.0.0:8080` |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_FROM` | No | Email delivery when set |
| `SMTP_USER`, `SMTP_PASS` | No | SMTP auth when required |
| `MPESA_SANDBOX` | No | Default `true`; set `false` with Daraja credentials |
| `MPESA_CONSUMER_KEY`, `MPESA_CONSUMER_SECRET` | For live | Safaricom API credentials |
| `MPESA_SHORTCODE`, `MPESA_PASSKEY`, `MPESA_CALLBACK_URL` | For live | STK push configuration |

## Bootstrap

1. Apply SQL migrations under `school_erp_server/sql/migrations/`.
2. Seed users and `user_school_memberships` from your identity source (not demo seed).
3. Seed `staff_class_assignments` / `staff_subject_assignments` for teacher scoping.
4. Start server: `dart run bin/server.dart` (or your process manager).
5. Point Flutter `API_BASE_URL` at the server; use HTTPS in production.

## Health

- `GET /health` — returns `persistence: mysql` when MySQL mode is enabled.

## Security checklist

- JWT-only tenant context (no reliance on `x-school-id` / `x-role`)
- Rate limiting on `/api/v1/auth/login`
- Security audit log (`security_audit_log`) enabled
- CORS restricted at reverse proxy for production origins

## Backup

- Daily MySQL logical backup (`mysqldump`) with 30-day retention
- Test restore quarterly

## Monitoring

- Structured HTTP logs from server (`http_request` events)
- Alert on 5xx rate and failed login spikes
