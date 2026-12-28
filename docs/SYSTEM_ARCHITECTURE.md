# System Architecture

## Overview

Dello School ERP is a **multi-tenant private-school platform** for Tanzania (TZS, boarding + day scholars).

```
┌─────────────────┐     HTTPS/JWT      ┌──────────────────────┐
│  Flutter Client │ ◄────────────────► │  Dart HTTP Server    │
│  (Web/Mobile/   │                    │  school_erp_server   │
│   Desktop)      │                    └──────────┬───────────┘
└─────────────────┘                               │
                                                  │ MySQL 8.4
                                                  ▼
                                       ┌──────────────────────┐
                                       │  school_erp database │
                                       │  (tenant-scoped)     │
                                       └──────────────────────┘
```

## Frontend (`school_erp_app`)

| Layer | Path | Responsibility |
|-------|------|----------------|
| Core | `lib/src/core/` | Auth, RBAC, guards, breakpoints |
| Config | `lib/src/config/` | Router, env (`API_BASE_URL`) |
| Services | `lib/src/services/network/` | Dio, retry, connectivity |
| Design system | `lib/src/design_system/` | Adaptive layouts, analytics, enterprise UI |
| Features | `lib/src/features/` | Domain modules (parent, workflow, academics, …) |
| Shared | `lib/src/shared/` | Scaffolds, tables, shells |

**State:** Riverpod  
**Routing:** GoRouter with `AdaptiveShell`  
**UI:** Material 3

## Backend (`school_erp_server`)

| Layer | Path | Responsibility |
|-------|------|----------------|
| HTTP | `lib/src/http/` | Route handlers per domain |
| Services | `lib/src/services/` | Business logic, analytics, exports |
| Repositories | `lib/src/repositories/` | MySQL + in-memory adapters |
| Auth | `lib/src/auth/` | JWT, refresh tokens, password hashing |
| Tenant | `lib/src/tenant/` | School resolution, RBAC enforcement |
| Config | `lib/src/config/security_config.dart` | Production strict mode |

**Entry:** `bin/main.dart` → `SchoolErpServer.fromEnv()`

## Security Model

- JWT access + refresh tokens
- MFA on login (when enabled for user)
- RBAC per route (`ErpRole` + tenant `school_id`)
- Rate limiting: auth (20/5min), API (300/min)
- Audit events on sensitive actions
- CORS allow-list in production

## Multi-School Tenancy

- Users may belong to multiple schools
- Active school + role selected at login/session
- Queries filtered by `school_id` (superAdmin may cross-tenant where allowed)

## Key RC1 Routes

| Route | Purpose |
|-------|---------|
| `/settings` | Enterprise settings center |
| `/audit` | Compliance center |
| `/executive` | Executive command center |
| `/reports/enterprise` | Reporting hub |
| `/parent/dashboard` | Parent portal |

## Related Docs

- [DATABASE_ARCHITECTURE.md](DATABASE_ARCHITECTURE.md)
- [ROLE_MATRIX.md](ROLE_MATRIX.md)
- [API_REFERENCE.md](API_REFERENCE.md)
- [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
