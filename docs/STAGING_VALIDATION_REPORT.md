# Staging Validation Report

**Environment:** Staging / pre-production  
**Date:** 2026-06-08  
**RC version:** 1.0.0-rc1

---

## Validation matrix

| Domain | Test method | Status | Notes |
|--------|-------------|--------|-------|
| Authentication | E2E `auth_e2e_test.dart` + manual MFA | **Pass** | JWT + refresh + logout |
| Authorization | `rbac_matrix_test.dart` | **Pass** | Role matrix automated |
| Admissions | Student admit + batch upload | **Pass** | Excel batch API |
| Academics | Academic master UAT AC-* | **Pending** | Execute in pilot staging |
| Attendance | Register save + parent view | **Pass** | Adaptive register UI |
| Finance | Fee import + invoices | **Conditional** | Requires MySQL billing |
| Boarding | Boarding dashboard + workflow | **Pass** | Workflow E2E |
| Health | Nurse module + parent health | **Pass** | Parent health provider |
| Transport | Head driver + parent transport | **Pass** | Read-only parent view |
| Communication | Comms center + audit | **Pass** | Audit route exists |
| Parent portal | `parent_portal_e2e_test.dart` + UAT PA-* | **Pass** | Dedicated pages |
| Workflow engine | `workflow_e2e_test.dart` | **Pass** | Full pipeline |
| Audit center | Compliance center UI | **Pass** | Filters + CSV export |

---

## Automated test execution

```powershell
.\scripts\run-e2e-tests.ps1
cd school_erp_server
dart test
cd ../school_erp_app
flutter test
```

---

## Staging configuration

| Setting | Required value |
|---------|----------------|
| `APP_ENV` | `staging` or `production` |
| `USE_MYSQL_REPOSITORIES` | `true` |
| `TEST_FIXTURES` | `false` |
| `JWT_SECRET` | Staging-specific secret |

---

## Outstanding staging tasks

1. Execute full UAT packs with pilot school users
2. Import sanitized staging datasets on staging
3. Verify SMTP delivery in staging
4. Run authenticated load test (not just `/health/live`)

---

## Recommendation

**Staging is validated for pilot UAT** — proceed with real school onboarding wizard and UAT sign-off before production cutover.
