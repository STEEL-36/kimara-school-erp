# school_erp v1.0.0

Initial enterprise scaffold release for a Tanzanian School ERP platform built with Flutter + Dart + Serverpod + MySQL.

## Highlights

- Cross-platform Flutter app foundation (Android, iOS, Web, Windows, Linux, macOS)
- Modular feature-first architecture for ERP domains
- Role-based auth/session scaffolding with refresh token lifecycle
- Workflow engine with stage-based approvals and action auditing
- Policy-driven SLA, escalation matrix, and notification channels
- Automation scan for timeout-based escalations + event persistence
- Analytics dashboards (workflow metrics, trends, SLA breaches)
- Docker Compose stack for backend, web frontend, MySQL, and Redis

## Backend

- HTTP API scaffold with role-guarded endpoints
- Repository abstractions with in-memory + MySQL implementations
- Policy settings APIs for live admin configuration
- Escalation event persistence and monitoring endpoints
- Export adapters for workflow audits (JSON rows, CSV, PDF placeholder)

## Frontend

- Material 3 responsive app shell
- Adaptive navigation for mobile/tablet/desktop
- Workflow dashboard, timeline, analytics, and policy settings screens
- Dio interceptors with token refresh and request retry behavior

## Ops & Delivery

- SQL schema + seed bootstrap scripts
- Deployment checklist and API contract docs
- Basic backend settings service tests

## Known Environment Constraints

- Local runtime in this session could not execute Flutter/Dart tooling due to permissions in Flutter cache.
- Docker daemon was unavailable in this session.
- All implementation work was completed as code/config scaffolding and docs, pending environment fixes to run full integration checks.
