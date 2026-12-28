# Phase 1 — Architecture, Gap Analysis, Dependency Map, Execution Plan

**Date:** 2026-05-29  
**System:** Dello School ERP (`school_erp_server` + `school_erp_app`)

---

## 1. Architecture Report

### 1.1 Server (`school_erp_server`)

| Layer | Responsibility | Key paths |
|-------|----------------|-----------|
| HTTP entry | `HttpServer`, CORS, routing | `lib/src/server.dart` |
| Routes | Modular `*_routes.dart` + inline handlers | `lib/src/http/` |
| Tenant | JWT → `TenantContext` | `lib/src/tenant/` |
| Auth | Login, refresh, switch-school/role | `lib/src/endpoints/auth_endpoint.dart` |
| Services | Business logic | `lib/src/services/` |
| Repositories | Persistence (InMemory / MySQL) | `lib/src/repositories/` |
| Models | DTOs | `lib/src/models/` |
| SQL | Migrations 002–017 | `sql/migrations/` |

**Persistence toggle:** `USE_MYSQL_REPOSITORIES=true` selects MySQL for core + factory modules (HR, timetable, leave, comms, automation).

**Always in-memory today:** Academic structure, school config, all operational role repos (driver, boarding, health, security, class/subject teacher assignments).

### 1.2 Flutter (`school_erp_app`)

| Layer | Responsibility |
|-------|----------------|
| Router | `go_router` role hubs | `lib/src/config/router/app_router.dart` |
| Auth | `AuthSession`, secure storage, JWT Dio | `lib/src/core/auth/`, `dio_provider.dart` |
| Features | 27 roles, dashboards, modules | `lib/src/features/` |
| Shell | Adaptive layout, school switcher (director only) | `lib/src/shared/layouts/adaptive_shell.dart` |

### 1.3 Multi-tenant model

```
Login → JWT (userId, roles, schoolIds, activeSchoolId, activeRole)
     → TenantResolver (membership validation)
     → TenantContext on each protected route
     → Repositories filter by school_id (where implemented)
```

---

## 2. Gap Analysis

### Critical

| ID | Issue | Impact |
|----|-------|--------|
| C1 | `DashboardService` hardcoded KPIs | False operational picture |
| C2 | Admin dashboard `/api/v1/dashboard/admin` unauthenticated | Data leak / spoofing |
| C3 | Academic structure in-memory only; no `school_id` scoping in service | Cross-tenant academic data risk |
| C4 | MySQL HR/timetable stub methods return empty | Production features broken in MySQL mode |
| C5 | Class/subject assignments in-memory only | Teacher scoping lost on restart / multi-instance |
| C6 | `seedDemo()` on non-MySQL startup | Violates no-demo-data rule |
| C7 | Finance `listInvoices()` not school-scoped | Cross-tenant invoice exposure |

### High

| ID | Issue |
|----|-------|
| H1 | `x-role` header still selects role server-side (client influence) |
| H2 | Flutter sends `x-role` / `x-user-id` on workflow |
| H3 | No rate limiting on auth / tenant denials |
| H4 | MFA in-memory only |
| H5 | Workflow GET (`/workflow/actions`, `/timeline`) without tenant |
| H6 | Operational role modules (15+) in-memory only |
| H7 | No CI/CD pipeline |
| H8 | Academic analytics / exam lifecycle not fully DB-backed |

### Medium

| ID | Issue |
|----|-------|
| M1 | Communication SMS/SMTP not integrated |
| M2 | Finance fee structures / billing runs incomplete |
| M3 | Catalog summary placeholder fields |
| M4 | Flutter role-switch UI missing |
| M5 | Login page demo credentials |
| M6 | Orphaned `FinancePage`, unused `NotificationsPage` |

### Low

| ID | Issue |
|----|-------|
| L1 | Dead `loadSchoolDirectorOverview` in dashboard repo |
| L2 | Static dashlet announcements |
| L3 | Payment gateway stubs (M-Pesa, etc.) |

---

## 3. Dependency Map

```mermaid
flowchart TB
  subgraph client [Flutter App]
    Auth[AuthSession JWT]
    Dio[Dio Bearer]
    UI[Role Dashboards]
  end

  subgraph server [school_erp_server]
    TR[TenantResolver]
    Routes[HTTP Routes]
    Svc[Services]
    Repo[Repositories]
    MySQL[(MySQL)]
    Mem[(InMemory)]
  end

  Auth --> Dio
  Dio --> TR
  TR --> Routes
  Routes --> Svc
  Svc --> Repo
  Repo --> MySQL
  Repo --> Mem

  Analytics[SchoolAnalyticsService] --> Svc
  Analytics --> Repo

  StaffScope[StaffScopeService] --> ClassRepo[ClassTeacherRepository]
  StaffScope --> SubjectRepo[SubjectTeacherRepository]
```

**Execution order (dependencies):**

1. Security fixes (tenant on all sensitive routes, remove x-role trust)  
2. MySQL stub completion (HR, timetable) — unblocks workflows  
3. Staff assignments MySQL — unblocks teacher scoping  
4. `SchoolAnalyticsService` — replaces `DashboardService`  
5. Finance school scoping  
6. Academic MySQL + school_id (larger; follows assignments)  
7. Flutter header cleanup + switchers  
8. Rate limit, CI, tests  

---

## 4. Execution Plan

| Phase | Scope | Priority | Status |
|-------|-------|----------|--------|
| 1 | This document | — | Done |
| 2 | Security: admin auth, workflow tenant, JWT-only role, finance scope | Critical | In progress |
| 3 | MySQL: timetable + HR stubs, staff assignments migration/repo | Critical | In progress |
| 4 | `SchoolAnalyticsService`, remove hardcoded dashboards | Critical | In progress |
| 5 | Academic MySQL migration + scoped repository | High | Planned |
| 6 | Finance billing (fee structures, runs) | High | Planned |
| 7 | Communication providers | Medium | Planned |
| 8 | Test suite expansion | High | In progress |
| 9 | Rate limit, MFA persistence, CI, deployment docs | High | In progress |
| 10 | Code quality / dead code | Medium | Planned |

---

## 5. Issue Register (by priority)

### Critical — target this sprint
- C1, C2, C4, C5, C6, C7

### High — target this sprint (partial)
- H1, H2, H3, H5, H7

### Medium/Low — follow-up sprints
- Remaining items

---

*Subsequent phase reports: `docs/PHASE_*_COMPLETION.md`*
