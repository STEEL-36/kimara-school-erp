# Single School Architecture

## Overview

Dello ERP operates as a **single institution** (`sch-1` — Dello Institution) with two **academic units**:

| Code | Scope |
|------|--------|
| `LOWER` | Pre + Primary (shared academic operations) |
| `SECONDARY` | Form 1–6 (independent academic operations) |

## What changed (v2)

- Removed multi-school tenant model (school switching, memberships as access boundary)
- Replaced `TenantResolver` with `AcademicUnitResolver`
- JWT carries `institutionId` + optional `activeAcademicUnit` (no `schoolIds`)
- `school_id` in database = institution reference; `academic_unit` scopes academic data

## Shared vs academic scope

**Shared (institution-wide):** Admissions, Student Registry, HR, Finance, Boarding, Transport, Health, Security, Parent Portal, Communication, Reporting, Auth, Settings, Executive dashboards.

**Academic (per unit):** Academic office, Headmaster, Teachers, Subject allocation, Timetable, Attendance, Examinations, Marks, Results, Promotions, Report cards.

## Runtime resolution

```
JWT → AcademicUnitResolver → AcademicUnitContext
  ├── institutionId (always sch-1)
  ├── activeAcademicUnit (LOWER | SECONDARY | null for shared roles)
  └── activeRole
```

Academic roles are filtered by `activeAcademicUnit`. Shared roles see all units.

## Migration

See `sql/migrations/037_single_school_refactor.sql` and `docs/MIGRATION_REPORT.md`.
