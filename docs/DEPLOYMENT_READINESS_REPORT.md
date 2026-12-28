# Deployment Readiness Report — Release Candidate 1

**Date:** 2026-06-04  
**Product:** Dello School ERP  
**Target:** Commercial pilot deployment (private schools, Tanzania)

---

## Executive Summary

| Area | Status | Score |
|------|--------|-------|
| Configuration & secrets | **Conditional** | 82/100 |
| Container packaging | **Conditional** | 78/100 |
| CI/CD | Partial | 70/100 |
| Database & migrations | Ready | 92/100 |
| Security hardening | Ready | 90/100 |
| Backup & recovery | Ready | 85/100 |
| Frontend production build | **Conditional** | 80/100 |

**Overall deployment readiness: 83/100** — suitable for controlled pilot with documented manual steps below.

---

## Environment Variables

### Server (required in production)

| Variable | Validation | Notes |
|----------|------------|-------|
| `APP_ENV` | `production` | Enables strict `SecurityConfig` |
| `JWT_SECRET` | ≥32 chars, not `dev_only_secret_change_me` | Enforced at startup with MySQL |
| `USE_MYSQL_REPOSITORIES` | `true` | Required for production persistence |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS` | Non-empty | No `MYSQL_URL` — discrete vars only |
| `CORS_ALLOWED_ORIGINS` | HTTPS origins, comma-separated | Empty = localhost-only |
| `AUTH_ALLOW_USERID_LOGIN` | `false` | Production default |
| `ALLOW_LEGACY_PASSWORD_FORMATS` | `false` | Forced off in strict mode |

### Server (recommended)

| Variable | Purpose |
|----------|---------|
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_FROM`, `SMTP_USER`, `SMTP_PASS` | Email delivery (stdout fallback if SMTP empty) |
| `MPESA_*` | Live payments (`MPESA_SANDBOX=false`) |
| `STRUCTURED_LOGS` | `true` |
| `WORKFLOW_AUTOMATION_*` | Background SLA scanning |

### Flutter (compile-time)

| Variable | Purpose |
|----------|---------|
| `API_BASE_URL` | `--dart-define=API_BASE_URL=https://api.yourschool.tz` |

Templates: `school_erp_server/.env.production.example`, `school_erp_app/.env.production.example`

---

## Findings & Remediation

### Critical (fix before public pilot)

1. **Server Docker image bakes `.env`** — `school_erp_server/Dockerfile` copies `.env` into image. **Remove** `COPY --from=build /app/.env /app/.env`; inject via `env_file` / secrets manager only.

2. **Flutter Docker build missing API URL** — `school_erp_app/Dockerfile` must use:
   ```dockerfile
   ARG API_BASE_URL=http://127.0.0.1:8080
   RUN flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL}
   ```
   And `docker-compose.yml` build args: `API_BASE_URL: ${API_BASE_URL:-http://localhost:8080}`

3. **Compose dev credentials** — `docker-compose.yml` uses weak MySQL passwords; acceptable for local dev only. Production must use external managed MySQL + secrets.

### High

4. **Backup script container name** — Fixed in RC1: `scripts/backup-mysql.ps1` and `restore-mysql.ps1` default to `school_erp_mysql` (matches compose).

5. **Redis provisioned but unused** — Redis service in compose is not consumed by server code. Safe to omit in production until implemented.

6. **No TLS in repo** — Terminate TLS at reverse proxy (nginx, Caddy, cloud LB). Add HSTS at proxy.

### Medium

7. **CI** — `.github/workflows/ci.yml` runs analyze + test; no CD, no Docker build, no Flutter web build in pipeline.

8. **Doc inconsistency** — `docs/DEPLOYMENT.md` references `DB_PASSWORD`; code uses `DB_PASS`.

9. **`config/production.yaml`** — Contains plaintext password; not loaded by runtime (dotenv only). Do not rely on YAML configs.

---

## Validation Checklist

```powershell
# Health
curl http://127.0.0.1:8080/health/live
curl http://127.0.0.1:8080/health/ready

# Migrations (through 032_audit_school_id.sql)
.\scripts\apply-migrations.ps1

# E2E
.\scripts\run-e2e-tests.ps1

# Backup
.\scripts\backup-mysql.ps1
```

---

## Production Bootstrap

1. Provision MySQL 8.4+, apply migrations.
2. Set production `.env` from `.env.production.example` (strong secrets).
3. Build server image without embedded `.env`.
4. Build Flutter web with production `API_BASE_URL`.
5. Configure reverse proxy + TLS + CORS allow-list.
6. Configure SMTP and M-Pesa for live notifications/payments.
7. Schedule `backup-mysql.ps1` (daily minimum).

---

## RC1 Changes (Phase 8)

- Backup/restore scripts aligned to `school_erp_mysql` container name.
- Production env template expanded (SMTP, CORS, M-Pesa, auth flags).
- Connection recovery banner + Dio connectivity reporting in Flutter shell.
- Settings center, compliance center, executive command center routes for operational maturity.

**Manual follow-up:** Apply Dockerfile and compose edits listed above if not yet merged (file permissions blocked automated patch in some environments).
