# School ERP — Security & Multi-Tenancy Hardening Report

**Date:** 2026-05-29  
**Scope:** Backend (`school_erp_server`) — architecture hardening only (no new modules, no demo data).

---

## 1. Security Vulnerability Report

| ID | Severity | Finding | Status |
|----|----------|---------|--------|
| V-01 | **Critical** | `x-school-id` header / `schoolId` query trusted for tenant scope on most routes | **Mitigated** — JWT `activeSchoolId` is authoritative; mismatches audited as `TENANT_CLIENT_SCHOOL_MISMATCH` |
| V-02 | **Critical** | `x-role` allowed arbitrary role escalation if header matched any JWT role name loosely | **Mitigated** — role must be in user’s assigned roles; otherwise `403` via `TenantAccessDenied` |
| V-03 | **High** | Legacy JWT (`userId.exp.sig`) lacked tenant claims | **Fixed** — JSON claim tokens only; legacy rejected |
| V-04 | **High** | Parent APIs: IDOR risk on `/parent/children/{id}/*` | **Mitigated** — `_assertLinked` + active-school check on every child endpoint |
| V-05 | **High** | Student list/detail without school filter | **Mitigated** — `listStudents(schoolId:)`, `getStudentInSchool` |
| V-06 | **Medium** | No centralized tenant middleware | **Fixed** — `TenantResolver` + `ResolveTenant` on all HTTP route classes |
| V-07 | **Medium** | No security audit for login/switch/denials | **Fixed** — `security_audit_log` + `SecurityAuditRepository` |
| V-08 | **Medium** | Search exposed all students cross-tenant | **Mitigated** — search scoped to `tenant.activeSchoolId` when authenticated |
| V-09 | **Low** | Public `/api/v1/tenant/branding?schoolId=` still accepts query (read-only branding) | **Accepted** — non-sensitive; authenticated routes ignore client school |
| V-10 | **Low** | Staff class/subject scoping not enforced server-side | **Open** — requires assignment tables + service guards (see §5) |

---

## 2. Tenant Isolation Report

### Enforcement layers

1. **JWT claims** (`JwtClaims`): `userId`, `roles`, `schoolIds`, `activeSchoolId`, `activeRole`
2. **TenantResolver** (middleware): Bearer token → membership validation → role validation
3. **TenantContext**: `assertSchoolAccess`, `enforceSchoolId`, `assertResourceSchool`
4. **TenantGuard** (services): stamp/create payloads with active school
5. **Repositories**: HR/leave/timetable interfaces already take `schoolId`; students/invoices MySQL paths updated where implemented

### Multi-school users

- `user_school_memberships` table + in-memory map for dev users
- `POST /api/v1/auth/switch-school` — only among `schoolIds` in membership (or `*` for platform)
- `POST /api/v1/auth/switch-role` — only among roles assigned to user

### Removed trust

- **Do not** send `x-school-id` for authorization (logged only on mismatch)
- **Do not** rely on `x-role` except to select among already-assigned roles

---

## 3. Repository Migration Report

| Module | In-memory | MySQL | `school_id` in SQL | Notes |
|--------|-----------|-------|-------------------|--------|
| Users / tokens / login | Yes | Yes | Partial | Existing |
| Students | Yes | Partial | Migration 016 index (column may need add) | `schoolId` on model + list filter |
| Finance / invoices | Yes | Partial | Yes | Parent join path |
| Workflow | Yes | Yes | Partial | |
| HR / payroll | Yes | **Yes** (`MysqlHrRepository`) | Yes (013) | Core CRUD + audit; extended entities stubbed |
| Leave (staff) | In HR repo | Yes | Yes | Via `MysqlHrRepository` |
| Student leave | Yes | **Yes** | Yes (010) | `MysqlStudentLeaveRepository` |
| Timetable | Yes | **Yes** | Yes (012) | Config/classrooms/timetables; entries stubbed |
| Communication | Yes | **Yes** | Yes (011) | `MysqlCommunicationCenterRepository` |
| Automation | Yes | **Yes** | Yes (015) | `MysqlAutomationRepository` |
| Security (gate) | Yes | Catalog MySQL | Via `MysqlCatalogRepository` | |
| Boarding | Yes | Catalog MySQL | Via `MysqlCatalogRepository` | |
| Memberships | Yes | **Yes** | Yes (016) | `MysqlUserSchoolMembershipRepository` |
| Security audit | Yes | **Yes** | Yes (016) | `MysqlSecurityAuditRepository` |

**Priority MySQL work remaining:** HR → Leave → Timetable → Communication → Automation → Security → Boarding (implement `Mysql*` classes mirroring `MysqlFinanceRepository` patterns).

---

## 4. Required Refactoring List (completed vs remaining)

### Completed

- [x] `JwtClaims` + `signClaims` / `verifyClaims`
- [x] `TenantResolver`, `TenantContext`, `TenantGuard`
- [x] All `*_routes.dart` use `resolveTenant` (not `resolveActor`)
- [x] `server.dart` wired: memberships, security audit, switch-school/role, `TenantAccessDenied` → 403
- [x] Parent service school + linkage checks
- [x] Student `schoolId` field + tenant-scoped list/get
- [x] Migration `016_security_tenant.sql`
- [x] Tests: `test/tenant_security_test.dart`

### Completed in follow-up pass

- [x] `TenantGuard.stampCreate` on student admission POST
- [x] Teacher class/subject scoping via `StaffScopeService` + `TenantContext`
- [x] Flutter: JWT-only auth headers; `AuthSession.schoolIds` / `activeSchoolId`; `/auth/switch-school`
- [x] Migration `017_students_school_id.sql`
- [x] `repository_factory.dart` + MySQL repos wired when `USE_MYSQL_REPOSITORIES=true`

### Remaining (optional hardening)

- [ ] Rate-limit failed tenant access per IP
- [ ] Full MySQL coverage for timetable entries, payslips, HR performance reviews (stubs return empty in MySQL mode)
- [ ] Role switch UI calling `/api/v1/auth/switch-role`

---

## 5. Production Readiness Improvements

| Area | Before | After |
|------|--------|-------|
| Tenant source of truth | Client headers | JWT |
| Auth API | Login only | + switch-school, switch-role, claim-rich tokens |
| Audit | Business audit only | + `security_audit_log` (login, switch, denials) |
| Error semantics | 401 for everything | 403 for forbidden tenant/role |
| Route consistency | Mixed `_resolveActor` | Unified `_resolveTenant` |

**Production checklist:** set strong `JWT_SECRET`, disable `AUTH_ALLOW_USERID_LOGIN` in prod, run migration 016, seed `user_school_memberships` from HR/identity system, enable MySQL repos when implementations are complete.

---

## 6. Enterprise Readiness Improvements

- **Platform operators:** `superAdmin` + `schoolIds` containing `*` for cross-school operations (still audited).
- **Regional / group admins:** multi-row `user_school_memberships`; switch-school without re-login.
- **Compliance:** security audit fields: `userId`, `schoolId`, `action`, `resource_type`, `ip_address`, `success`, `detail`.
- **Defense in depth:** repository `WHERE school_id = ?` + service `TenantGuard` + middleware JWT (three layers).
- **IDOR:** parent and student detail paths require linkage + school match.

---

## API changes (clients)

Login/refresh response now includes:

```json
{
  "schoolIds": ["sch-1", "sch-2"],
  "activeSchoolId": "sch-1",
  "activeRole": "headmaster"
}
```

New endpoints:

- `POST /api/v1/auth/switch-school` — body: `{ "schoolId": "sch-2" }`
- `POST /api/v1/auth/switch-role` — body: `{ "role": "schoolDirector" }`

Authorization header: `Bearer <accessToken>` (required). `x-school-id` is **ignored** for authorization.
