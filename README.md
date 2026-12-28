# school_erp

Enterprise-grade School ERP scaffold for Tanzanian private schools using Flutter, Dart, Serverpod, and MySQL.

## Stack

- Frontend: Flutter, Material 3, Riverpod, GoRouter, Dio, Responsive Framework
- Backend: Serverpod (Dart), REST endpoints, WebSocket-ready services
- Database: MySQL
- Infrastructure: Docker, Docker Compose, Redis
- Notifications: Firebase Cloud Messaging + SMS abstraction

## Project Structure

- `school_erp_app/` Flutter application (cross-platform)
- `school_erp_server/` Serverpod backend services and modules
- `docker-compose.yml` Local infrastructure stack

## ERP Domains

- Authentication + RBAC (Super Admin, Admin, Academic, Accounts, Teacher, Parent, etc.)
- Students / Parents
- Academics (timetable, exams, results, attendance)
- Finance (fees, payments, receipts)
- Boarding, Health, Security
- Discipline, Transport, Kitchen
- Workflow engine for approvals (leave, medication, travel, emergency)

## Phase 2 Implemented APIs (Scaffold)

- `GET /health`
- `POST /api/v1/auth/login`
- `GET /api/v1/students` (role header required: `x-role`)
- `GET /api/v1/dashboard/admin`
- `GET /api/v1/workflow/routes?type=boarding|medical|day_scholar`
- `GET /api/v1/notifications/stream`

## Phase 3 Implemented APIs (Scaffold)

- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/logout`
- `GET /api/v1/finance/invoices`
- `POST /api/v1/finance/payments`
- `POST /api/v1/workflow/actions`
- `GET /api/v1/workflow/actions?requestId=<id>`

## Phase 4 Implemented Foundations

- Repository pattern introduced for `students` and `finance`:
  - In-memory repositories for local development
  - MySQL repositories selectable via `USE_MYSQL_REPOSITORIES=true`
- Workflow transition guard service added:
  - stage-aware action validation
  - role-stage enforcement before actions are accepted
- Frontend Dio interceptor upgraded:
  - automatic `Authorization` and role headers
  - automatic token refresh and request retry on `401`

## Phase 5 Implemented Persistence

- Refresh token persistence now uses repository abstraction:
  - `InMemoryTokenRepository` (dev fallback)
  - `MysqlTokenRepository` (stores hashed tokens in `refresh_tokens`)
- Workflow stage persistence now uses repository abstraction:
  - `InMemoryWorkflowStateRepository`
  - `MysqlWorkflowStateRepository` (reads/writes `workflow_requests.current_stage` and `status`)
- `AuthEndpoint` and workflow transition/action services are now async and persistence-driven.

## Phase 6 Implemented Workflow Hardening

- Added workflow request creation endpoint:
  - `POST /api/v1/workflow/requests` (parent role required)
- Enforced strict request existence before action execution.
- Workflow action logs now use repository abstraction:
  - `InMemoryWorkflowActionRepository`
  - `MysqlWorkflowActionRepository` (persists to `workflow_actions`)
- Workflow action schema now captures `actor_role`.

## Phase 7 Implemented Audit & Query APIs

- Added role/stage-aware request listing:
  - `GET /api/v1/workflow/requests?stage=<stageName>`
- Added workflow timeline endpoint:
  - `GET /api/v1/workflow/timeline?requestId=<id>`
- Added stricter stage-action matrix validation (e.g. `FINAL_APPROVE` only at administration stage).
- Workflow service can now return role-filtered pending requests for dashboards.

## Phase 8 Implemented Workflow UX & Export

- Added Flutter workflow dashboard screen:
  - `WorkflowPage` with role-based request listing
- Added Flutter workflow timeline screen:
  - `WorkflowTimelinePage` with stage and action history cards
- Added backend audit export endpoint:
  - `GET /api/v1/workflow/audit/export?requestId=<id>` (admin roles)
- Added workflow transition notification hook scaffold in backend:
  - stage-change event payload for push/SMS/in-app queueing

## Phase 9 Implemented Interactive Approvals

- Dashboard now includes workflow queue widget with pending/visible counts.
- Workflow timeline now supports action submission from UI:
  - review / recommend / escalate / reject / final approve
  - notes input and immediate timeline refresh
- Audit export endpoint now supports format adapters:
  - `json_rows` (default)
  - `csv`
  - `pdf` (base64 placeholder pipeline)

## Phase 10 Implemented Workflow Analytics

- Added backend analytics endpoint:
  - `GET /api/v1/workflow/analytics`
  - Returns totals, approval/rejection rates, average actions per request, and stage funnel counts.
- Added Flutter analytics screen with cards + charts:
  - `WorkflowAnalyticsPage`
  - Pie chart (approved/pending/rejected) and bar chart (stage funnel)
- Added quick navigation to analytics from workflow dashboard app bar.

## Phase 11 Implemented Trend & SLA Insights

- Added backend trend analytics endpoint:
  - `GET /api/v1/workflow/analytics/trends?days=7&slaHours=48`
  - returns daily request volume and SLA breach counts for pending requests.
- Added executive dashboard panel (admin/super-admin):
  - workflow trend bars (daily volume)
  - SLA breach indicator
- Added frontend provider/repository support for trend analytics.

## Phase 12 Implemented SLA Profiles

- Added workflow-type SLA profiles in backend analytics:
  - `BOARDING: 72h`
  - `MEDICAL: 24h`
  - `DAY_SCHOLAR: 48h`
- Trend endpoint now returns:
  - `slaProfileHours`
  - `slaBreachesByType`
- Executive dashboard now shows SLA breach breakdown chips by workflow type.
- Workflow analytics page now displays SLA profile and breach breakdown by type.

## Phase 13 Implemented Configurable SLA Policies

- Added persistent settings storage (`system_settings`) for runtime policy control.
- Added admin settings APIs:
  - `GET /api/v1/settings/sla-profiles`
  - `PUT /api/v1/settings/sla-profiles`
- Workflow trend analytics now reads SLA policy from settings (not hardcoded only).
- Added admin controls in analytics UI to update:
  - Boarding SLA hours
  - Medical SLA hours
  - Day Scholar SLA hours

## Phase 14 Implemented Policy Module

- Added workflow policy settings APIs (admin):
  - `GET /api/v1/settings/workflow-policy`
  - `PUT /api/v1/settings/workflow-policy`
- Added persistent policy storage support for:
  - notification channels
  - stage timeout hours
  - escalation matrix
- Added Flutter `WorkflowPolicySettingsPage` for live policy management.
- Added navigation shortcut from analytics to policy settings.

## Phase 15 Runtime Policy Enforcement

- Workflow notifications are now channel-aware at runtime using policy settings.
- Workflow action responses now include escalation target metadata when action is `ESCALATE`.
- Added timeout auto-escalation scan endpoint:
  - `POST /api/v1/workflow/automation/scan-timeouts`
  - uses configured stage timeouts and escalation matrix.
- Added admin UI trigger to run timeout scan from policy settings page.

## Phase 16 Automation & Event Persistence

- Added scheduled timeout scan loop (configurable with env):
  - `WORKFLOW_AUTOMATION_ENABLED`
  - `WORKFLOW_AUTOMATION_INTERVAL_MINUTES`
- Added escalation event persistence:
  - `escalation_events` table
  - in-memory + MySQL repository implementations
- Added escalation monitoring API:
  - `GET /api/v1/workflow/automation/events?limit=20`
- Policy settings UI now supports:
  - refresh recent escalation events
  - view escalation event timeline cards

## Final Hardening Sweep

- Added API contract document:
  - `API_CONTRACT.md`
- Added deployment checklist:
  - `DEPLOYMENT_CHECKLIST.md`
- Added SQL bootstrap seed script:
  - `school_erp_server/sql/seed.sql`
- Added backend test scaffolding:
  - `school_erp_server/test/settings_service_test.dart`

## Release Packaging

- Added release notes:
  - `RELEASE_NOTES_v1.0.0.md`
- Added environment templates:
  - `school_erp_server/.env.staging.example`
  - `school_erp_server/.env.production.example`
  - `school_erp_app/.env.staging.example`
  - `school_erp_app/.env.production.example`
- Added one-command bootstrap script:
  - `scripts/bootstrap.sh`
  - Usage: `./scripts/bootstrap.sh`

## Quick Start

### Windows 11

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\setup-path.ps1
```

Then open a **new** terminal:

```powershell
docker compose up -d mysql redis
cd school_erp_server; dart run bin/main.dart
# separate terminal:
cd school_erp_app; flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Requires: Git, Flutter SDK, Docker Desktop (for MySQL + Redis). If bootstrap was interrupted, run `.\scripts\bootstrap-continue.ps1`.

If Docker shows **Virtualization support not detected**, see [docs/DOCKER-WINDOWS.md](docs/DOCKER-WINDOWS.md) (BIOS + WSL2). Temporary dev without MySQL: set `USE_MYSQL_REPOSITORIES=false` in `school_erp_server/.env`.

### Linux / macOS

1. Install Flutter stable and Dart SDK (non-root user recommended).
2. Install Serverpod CLI:
   - `dart pub global activate serverpod_cli`
3. Start infrastructure:
   - `docker compose up -d`
4. Flutter app:
   - `cd school_erp_app && flutter pub get && flutter run -d chrome`
5. Server:
   - `cd school_erp_server && dart pub get && serverpod generate && dart run bin/main.dart`

## Notes

- The current environment reported Flutter permission issues in cache paths and missing `serverpod` CLI.
- Architecture and configuration are fully scaffolded to be production-ready once toolchain setup is corrected.
