# Production Go-Live Checklist

Use this checklist 48 hours before and at cutover.

## Database

- [ ] MySQL 8.4+ provisioned (managed service recommended)
- [ ] Migrations applied through `032_audit_school_id.sql`
- [ ] `USE_MYSQL_REPOSITORIES=true`
- [ ] Connection pool sized for expected load
- [ ] No public MySQL port exposure

## Backups

- [ ] `backup-mysql.ps1` scheduled daily
- [ ] Off-site backup copy verified
- [ ] Restore drill completed on staging (`restore-mysql.ps1`)
- [ ] RPO/RTO agreed with school leadership

## Restore drill

- [ ] Restore to clean DB from latest backup
- [ ] Login smoke test post-restore
- [ ] Document restore time

## Email (SMTP)

- [ ] `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS` set
- [ ] Test message delivered
- [ ] `SMTP_FROM` matches school domain

## Notifications

- [ ] In-app notifications working
- [ ] Email notifications for workflow events (if configured)
- [ ] FCM configured for mobile (if using native apps)

## Security

- [ ] `APP_ENV=production`
- [ ] `JWT_SECRET` ≥32 chars, unique per environment
- [ ] `AUTH_ALLOW_USERID_LOGIN=false`
- [ ] `CORS_ALLOWED_ORIGINS` set to production web URL
- [ ] TLS terminated at reverse proxy
- [ ] MFA enabled for admin accounts

## RBAC

- [ ] `rbac_matrix_test.dart` green
- [ ] Tenant isolation E2E green
- [ ] Parent cannot access admin routes verified

## MFA

- [ ] Admin users enrolled in MFA
- [ ] MFA flow tested on mobile and desktop

## Audit

- [ ] `/audit` compliance center accessible to administration
- [ ] Sample actions generate audit events

## Reports

- [ ] `/reports/enterprise` exports functional
- [ ] Headmaster/director report download tested

## Student 360

- [ ] Random sample of 10 students load all tabs
- [ ] Performance acceptable on mobile

## Parent portal

- [ ] Parent UAT pack PA-01 through PA-07 passed
- [ ] Child linking verified for pilot families

## Communication center

- [ ] Announcement publish + parent view
- [ ] Message send/receive smoke test

## Application deployment

- [ ] Server deployed without `.env` in image
- [ ] Flutter web built with production `API_BASE_URL`
- [ ] `/health/ready` returns 200
- [ ] Load test at 250 users acceptable (see LOAD_TEST_RESULTS.md)

## Sign-off

| Role | Name | Date | Approved |
|------|------|------|----------|
| School Director | | | |
| IT Lead | | | |
| Dello Implementation | | | |
