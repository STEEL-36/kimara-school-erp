# Deployment Checklist

## 1) Environment & Secrets

- [ ] Use non-root runtime users for Flutter/Dart processes.
- [ ] Set production DB credentials in `school_erp_server/.env`.
- [ ] Rotate `JWT_SECRET` to a strong random value.
- [ ] Set `USE_MYSQL_REPOSITORIES=true` in production.
- [ ] Configure `WORKFLOW_AUTOMATION_ENABLED=true`.
- [ ] Tune `WORKFLOW_AUTOMATION_INTERVAL_MINUTES`.

## 2) Infrastructure

- [ ] Provision MySQL 8+ and Redis 7+.
- [ ] Apply SQL schema from `school_erp_server/sql/init.sql`.
- [ ] Apply seed data from `school_erp_server/sql/seed.sql` (optional bootstrap).
- [ ] Verify storage backup policy (database snapshots, retention).
- [ ] Configure TLS for API and web frontend endpoints.

## 3) Backend Verification

- [ ] `dart pub get` in `school_erp_server`.
- [ ] Start server and verify `/health`.
- [ ] Validate auth flow (`login` -> `refresh` -> `logout`).
- [ ] Validate workflow create/action/timeline.
- [ ] Validate timeout scan endpoint and event listing.
- [ ] Validate settings update and persistence after restart.

## 4) Frontend Verification

- [ ] `flutter pub get` in `school_erp_app`.
- [ ] Run web build and open dashboard.
- [ ] Verify role-based navigation + guards.
- [ ] Verify workflow analytics page renders.
- [ ] Verify policy settings page updates live policy.
- [ ] Verify timeline action submission and refresh.

## 5) Observability & Operations

- [ ] Centralize logs (API + automation loop).
- [ ] Alert on failed scheduler scans.
- [ ] Alert on high SLA breach counts.
- [ ] Define incident runbook for workflow stuck states.

## 6) Security & Access

- [ ] Verify RBAC paths for all admin endpoints.
- [ ] Restrict settings/automation endpoints to admin roles only.
- [ ] Audit token storage and refresh revocation behavior.
- [ ] Review CORS policy for web deployment domains.
