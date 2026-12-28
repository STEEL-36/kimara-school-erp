# Database Architecture

## Engine

- **MySQL 8.4** (InnoDB)
- Schema bootstrap: `school_erp_server/sql/init.sql`
- Migrations: `school_erp_server/sql/migrations/` (001–032)

## Tenancy

- Most tables include `school_id` (VARCHAR)
- Migration `032_audit_school_id.sql` adds tenant scope to audit events
- Application enforces tenant filter via `TenantResolver`

## Core Table Groups

### Identity & access

| Table | Purpose |
|-------|---------|
| `users`, `user_roles`, `user_schools` | Accounts and role assignments |
| `refresh_tokens` | Session lifecycle |
| `security_audit_log` | Denied access / auth failures |

### Students & academics

| Table | Purpose |
|-------|---------|
| `students` | Student master |
| `academic_*` catalog tables | Classes, subjects, marks |
| `attendance` | Daily attendance aggregates |

### Finance

| Table | Purpose |
|-------|---------|
| `invoices`, `payments` | Fee billing and collections |

### Workflow

| Table | Purpose |
|-------|---------|
| `workflow_requests`, `workflow_actions` | Approval pipelines |
| `system_settings` | SLA profiles, workflow policy JSON |

### Audit & compliance

| Table | Purpose |
|-------|---------|
| `audit_events` | Central immutable audit log |
| `communication_center_audit` | Messaging audit |
| `automation_audit` | Rule execution audit |
| `hr_audit`, `timetable_audit`, `student_leave_audit` | Module-specific trails |

### Operations catalog

Generic key-value catalog pattern for dormitories, vehicles, gate passes, medical records, discipline cases, etc.

## Persistence Mode

| `USE_MYSQL_REPOSITORIES` | Behavior |
|--------------------------|----------|
| `false` | In-memory dev repositories |
| `true` | MySQL only (production) |

## Backup

- Script: `scripts/backup-mysql.ps1`
- Target container: `school_erp_mysql`
- See [BACKUP_GUIDE.md](BACKUP_GUIDE.md)

## Connection Configuration

```
DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASS
```

No single `MYSQL_URL` — discrete environment variables.
