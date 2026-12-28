# Backup & Recovery Procedures

## Full backup

```powershell
.\scripts\backup-mysql.ps1
```

Backups are written to `backups/school_erp-YYYYMMDD-HHmmss.sql`.

## Restore to Docker MySQL

```powershell
.\scripts\restore-mysql.ps1 -BackupFile backups\school_erp-20260608-120000.sql
```

## Post-restore verification

1. `GET /health/ready` — MySQL check should be `ok`
2. Login as school administration user
3. Confirm student count matches pre-backup expectations
4. Spot-check finance invoices and workflow requests for the active school

## Recovery objectives

| Scenario | RPO | RTO |
|----------|-----|-----|
| Single table corruption | Last nightly backup | < 1 hour |
| Full database loss | Last backup | < 4 hours |

## Incremental strategy

Schedule `backup-mysql.ps1` via Windows Task Scheduler or cron on the DB host. Retain 7 daily + 4 weekly dumps off-server.
