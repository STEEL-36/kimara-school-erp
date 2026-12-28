# Deployment Validation Checklist

## Pre-deploy

- [ ] `JWT_SECRET` set (32+ chars, not dev default)
- [ ] `USE_MYSQL_REPOSITORIES=true`
- [ ] `CORS_ALLOWED_ORIGINS` lists production web origin(s)
- [ ] `AUTH_ALLOW_USERID_LOGIN=false`
- [ ] Migrations applied through `032_audit_school_id.sql`
- [ ] `dart test` + E2E suite green in CI

## Health probes

| Endpoint | Purpose |
|----------|---------|
| `GET /health/live` | Process alive (load balancer) |
| `GET /health/ready` | MySQL connectivity when persistence enabled |

## Rollback

1. Stop API container / service
2. `scripts/restore-mysql.ps1` to previous backup if schema/data migration failed
3. Redeploy prior container image tag
4. Verify `/health/ready` and smoke login

## Upgrade

1. Backup database (`scripts/backup-mysql.ps1`)
2. Apply new SQL migrations
3. Deploy new server image
4. Deploy new Flutter web build
5. Run `scripts/run-e2e-tests.ps1` against staging

## Secret management

- Never commit `.env` files
- Use `school_erp_server/.env.production.example` as template
- Rotate `JWT_SECRET` only with forced re-login (invalidate refresh tokens)
