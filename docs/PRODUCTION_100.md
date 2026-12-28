# Dello School ERP — Production 100% (excluding payments)

## Enable production mode

```bash
export USE_MYSQL_REPOSITORIES=true
# Apply all migrations 001–021 under school_erp_server/sql/migrations/
# Migration 022 (payment_transactions) is optional — payment gateways deferred
```

Optional messaging:

```bash
export SMTP_HOST=smtp.example.com
export SMTP_PORT=587
export SMTP_FROM=noreply@your-school.tz
export SMTP_USER=...
export SMTP_PASS=...
```

On startup, the server only backfills missing white-label branding for schools already in the database (no demo schools or catalog rows are inserted).

## Completion status

| Area | Status |
|------|--------|
| JWT tenant security, rate limits, workflow school scoping | Done |
| MySQL: users, students, finance (ledger), HR, timetable, academics | Done |
| MySQL: school config, MFA, billing runs, message delivery audit | Done |
| Catalog-backed operational roles (transport, boarding, discipline, security, health, kitchen, secretary, printing, headmaster, guardian, driver, security guard, director) | Done |
| Director dashboard via `SchoolAnalyticsService` (not static in-memory metrics) | Done |
| Real TOTP MFA | Done |
| SMTP email delivery | Done |
| Flutter: role switcher, API-driven KPIs, no debug-only fake finance in profile sheets | Done |
| CI: `server`, `server-mysql`, `flutter` jobs | Done |
| **Payment gateways (M-Pesa / card)** | **Deferred** |
| E2E browser tests | Optional follow-up |

## Architecture

- **JWT** is sole authority for `activeSchoolId` / `activeRole`
- Do not trust client `x-school-id`, `x-user-id`, or `x-role` for authorization
- **Catalog** (`erp_catalog_records`) holds cross-module operational lists when `USE_MYSQL_REPOSITORIES=true`
- **Subject teacher** → `subject_teacher_records`; **Academic** → `academic_records` per school

## API highlights

- `GET/POST /api/v1/finance/fee-structures`, `POST /api/v1/finance/billing-runs`
- MFA routes with MySQL persistence and TOTP verification
- `POST /api/v1/auth/switch-role` for multi-role users

## Verification

```bash
cd school_erp_server && dart analyze lib && dart test
cd school_erp_app && flutter analyze && flutter test
./scripts/start-all.sh   # API :8080, Flutter web :7357
```

Expected: **39** server unit tests. MySQL integration runs in CI when `CI_MYSQL=true`. Use `sql/seed.sql` for role codes and workflow defaults only; create users and schools via onboarding.
