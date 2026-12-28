# Disaster Recovery Guide

## Objectives

| Metric | Target |
|--------|--------|
| RPO (data loss) | ≤ 24 hours (daily backup) |
| RTO (restore time) | ≤ 4 hours (pilot) |

## Scenarios

### 1. Database corruption / accidental delete

1. Stop API server (prevent writes)
2. Identify last good backup in `backups/`
3. Restore:
   ```powershell
   .\scripts\restore-mysql.ps1 -InputFile backups\school_erp-YYYYMMDD-HHmmss.sql
   ```
4. Verify row counts / login test
5. Restart server

### 2. Full server loss

1. Provision new VM/container host
2. Restore MySQL from off-site backup
3. Deploy server image with production `.env` from vault
4. Deploy Flutter web with correct `API_BASE_URL`
5. Update DNS / TLS certificates
6. Run health checks and smoke tests

### 3. JWT secret compromise

1. Rotate `JWT_SECRET` in environment
2. Restart server (invalidates all access tokens)
3. Users re-login (refresh tokens also invalidated on restart policy — verify `refresh_tokens` table)
4. Audit `security_audit_log` and `audit_events`

### 4. Partial tenant data issue

1. Use compliance center (`/audit`) to identify affected records
2. Restore single-tenant data from backup to staging DB
3. Export/import specific tables with `school_id` filter (manual DBA procedure)

## Post-incident

- Document timeline in incident log
- Update [TOP_REMAINING_RISKS.md](TOP_REMAINING_RISKS.md) if new gap found
- Run `.\scripts\run-e2e-tests.ps1` on restored environment

## Related

- [RECOVERY.md](RECOVERY.md) (original recovery doc)
- [BACKUP_GUIDE.md](BACKUP_GUIDE.md)
