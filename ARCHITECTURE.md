# Enterprise Architecture Blueprint

## Frontend (`school_erp_app`)

`lib/src/` layers:

- `core/`: auth session, RBAC, guards, base errors
- `config/`: environment variables, API endpoints, bootstrap config
- `services/`: Dio, secure token storage, notification integration
- `theme/`: Material 3 light/dark theme tokens
- `shared/`: reusable widgets, layouts, adaptive navigation shells
- `features/`: feature-first business modules

Feature folder convention:

- `data/`: DTOs, API data sources, repositories
- `domain/`: entities, use-cases, policies
- `presentation/`: pages/screens
- `providers/`: Riverpod providers
- `widgets/`: feature-scoped reusable widgets

## Backend (`school_erp_server`)

- `src/endpoints/`: API endpoints (auth, workflow, modules)
- `src/services/`: business logic and orchestration
- `src/models/`: domain enums, model contracts
- `src/auth/`: JWT and refresh token lifecycle
- `src/workflows/`: stage engine, approval transitions
- `src/utils/`: logging, exception mapping, serializers
- `config/`: development/production configuration

## RBAC Rules

- Final approval is restricted to `administration`.
- Parents can access only linked child records.
- Other roles can review/escalate/recommend based on stage permissions.

## Workflow Pipelines

- Boarding: Parent -> Class Teacher -> Boarding -> Administration -> Security
- Medical: Parent -> Teacher -> Health -> Administration -> Security
- Day Scholar: Parent -> Teacher -> Administration

All workflow actions must create immutable audit logs.

## Realtime

- Redis-backed pub/sub channels for live dashboards, notifications, approvals.
- WebSocket channels for attendance, clearance, and alert updates.

## Reporting & Files

- Reporting pipeline supports PDF and Excel adapters.
- File storage abstraction for profile photos, medical files, certificates, reports.

## Tanzanian Context

- Monetary formatting expected in `TZS`.
- Supports both boarding and day scholar models as first-class student types.
