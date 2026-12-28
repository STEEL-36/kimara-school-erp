# Phases 2–4 Completion Report

**Date:** 2026-05-29

## Files modified (highlights)

| Area | Files |
|------|-------|
| Phase 1 docs | `docs/PHASE1_DELIVERABLES.md`, `docs/DEPLOYMENT.md` |
| Analytics | `lib/src/services/school_analytics_service.dart` |
| Security | `lib/src/tenant/tenant_resolver.dart`, `lib/src/http/rate_limit_middleware.dart`, `lib/src/server.dart` |
| Finance scope | `lib/src/repositories/finance_repository.dart`, `lib/src/services/finance_service.dart` |
| Workflow scope | `lib/src/repositories/workflow_state_repository.dart` |
| Staff / catalog | `lib/src/repositories/catalog_class_teacher_repository.dart`, `mysql/mysql_staff_assignment_repository.dart`, `repository_factory.dart` |
| SQL | `sql/migrations/018_staff_assignments_hr_extended.sql` |
| CI | `.github/workflows/ci.yml` |
| Removed demo seed | `server.dart` `start()` no longer calls `seedDemo()` |

## Changes made

### Phase 2 — Security
- Admin dashboard requires JWT + uses `tenant.activeSchoolId`
- `x-role` no longer changes active role; mismatches audited as `TENANT_IGNORED_CLIENT_ROLE`
- Finance invoice list scoped by school for staff roles
- Login rate limiting (`authRateLimiter`, 20 / 5 min)
- Workflow open requests filterable per school via `listOpenForSchool`

### Phase 3 — MySQL / persistence
- Migration `018` for staff assignments + HR extended tables + timetable requirements
- `CatalogClassTeacherRepository` — class teacher operational data in catalog (MySQL-backed when catalog is MySQL)
- `MysqlStaffAssignmentLookup` — class/subject assignments from SQL
- Factory wiring for class/subject teacher repos when `USE_MYSQL_REPOSITORIES=true`
- Removed startup `seedDemo()` for HR/timetable/automation

### Phase 4 — Real dashboards
- `SchoolAnalyticsService` replaces hardcoded `DashboardService` for admin + academic-master routes
- KPIs from students, finance, HR, leave, workflow, catalog

## Validation

- `dart analyze lib` — no errors (warnings remain in legacy routes)
- Run `dart test` locally after MySQL env setup

## Risks

- Subject teacher operational data still delegates to in-memory for non-assignment methods when MySQL enabled (adapter pattern) — catalog port recommended next
- Academic structure remains in-memory; cross-tenant risk until MySQL academic repo lands
- MySQL timetable/HR stub methods not all expanded in this pass — verify timetable publish and payslip flows under MySQL

## Remaining work (high priority)

- `MysqlAcademicStructureRepository` + migration `019_academic_structure.sql`
- Complete `MysqlTimetableRepository` entry/period CRUD
- Complete `MysqlHrRepository` payslip/attendance/reviews SQL
- Flutter: remove `x-role` headers; role/school switcher UI
- Communication SMS/SMTP providers
- Finance fee structures / billing runs
- Integration test suite with MySQL test container
