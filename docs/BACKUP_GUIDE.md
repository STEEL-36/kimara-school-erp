# Backup Guide

## What to backup

| Asset | Method |
|-------|--------|
| MySQL database | `mysqldump` via script |
| Server `.env` | Secrets manager / encrypted store |
| Uploaded files | Filesystem snapshot (if using local storage) |

## Automated backup (Docker)

```powershell
.\scripts\backup-mysql.ps1
```

Defaults:
- Container: `school_erp_mysql`
- Database: `school_erp`
- Output: `backups/school_erp-YYYYMMDD-HHmmss.sql`

Override parameters:

```powershell
.\scripts\backup-mysql.ps1 -ContainerName school_erp_mysql -Password your_root_password
```

## Schedule

| Environment | Frequency | Retention |
|-------------|-----------|-----------|
| Production | Daily (minimum) | 30 days |
| Staging | Weekly | 14 days |

Use Windows Task Scheduler or cron on Linux host running Docker.

## Verify backup

```powershell
# Restore to test database (see DISASTER_RECOVERY_GUIDE.md)
.\scripts\restore-mysql.ps1 -InputFile backups\school_erp-20260604-120000.sql
```

## Pre-backup checklist

- [ ] No long-running migration in progress
- [ ] Sufficient disk space in `backups/`
- [ ] Backup file size reasonable vs prior day

## Off-site copy

Copy `backups/*.sql` to object storage (S3, Azure Blob) encrypted at rest.
