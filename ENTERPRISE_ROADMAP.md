# School ERP — Enterprise Roadmap

This document maps the **full specification** to the current codebase and phased delivery plan.

## Current stack (working today)

| Layer | Technology | Status |
|-------|------------|--------|
| Client | Flutter 3, Riverpod, GoRouter, Dio, Material 3 | Production-style UI |
| API | Dart `HttpServer` (custom routes) | Running on port 8080 |
| Auth | JWT + refresh tokens + email login | **Implemented** (demo + MySQL-ready) |
| Data | In-memory (default) or MySQL (`USE_MYSQL_REPOSITORIES=true`) | Catalog + invoices in `erp_catalog_records` |
| Workflows | Boarding / medical / day scholar pipelines | **Working** with audit log |
| Docker | MySQL, Redis, server, Flutter web | Compose file present |

> **Note:** `serverpod` is listed in `pubspec.yaml` for future migration; runtime today is the custom Dart server under `school_erp_server/lib/src/server.dart`.

## Demo accounts (password: `demo`)

| Email | Role |
|-------|------|
| admin@schoolerp.com | Super Admin + Administration |
| parent@schoolerp.com | Parent (sees linked child only) |
| teacher@schoolerp.com | Teacher + Class Teacher |
| academic@schoolerp.com | Academic Master |
| accounts@schoolerp.com | Accounts Staff |
| health@schoolerp.com | Health Officer |
| security@schoolerp.com | Security Officer |
| boarding@schoolerp.com | Boarding Guardian |

## Run locally

```bash
# Terminal 1 — API
cd school_erp_server && dart run bin/main.dart

# Terminal 2 — Flutter web
cd school_erp_app && flutter run -d web-server \
  --web-port=7357 --web-hostname=127.0.0.1 \
  --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Open **http://127.0.0.1:7357** (not `about:blank`).

Or: `./scripts/start-all.sh`

### MySQL persistence (all modules)

```bash
# Option A — Docker MySQL + API with persistence
./scripts/dev-mysql.sh

# Option B — manual
docker compose up -d mysql
# Set in school_erp_server/.env: USE_MYSQL_REPOSITORIES=true, DB_HOST=127.0.0.1
mysql ... < school_erp_server/sql/migrations/002_erp_catalog.sql
mysql ... < school_erp_server/sql/seed_catalog.sql
cd school_erp_server && dart run bin/main.dart
```

Verify: `curl http://127.0.0.1:8080/health` → `"persistence":"mysql"`

Data survives server restarts. Add a dormitory, restart API — it remains.

## Phase 1 — Foundation (done / in progress)

- [x] Feature-based Flutter architecture
- [x] Premium responsive shell (mobile bottom nav, tablet rail, desktop sidebar)
- [x] JWT authentication with email/password
- [x] Role-based navigation and route guards
- [x] Parent-scoped students API
- [x] Role-aware dashboards (admin / parent / role overview)
- [x] Workflow engine with final admin approval
- [x] Persist sessions with `flutter_secure_storage`
- [x] bcrypt password hashing for MySQL users
- [x] Login lockout + audit trail + admin audit UI
- [x] Password policy API + MFA enrollment hooks
- [x] Structured JSON request logging (`STRUCTURED_LOGS=false` to disable)

## Phase 2 — Core academics & students

- [x] Module UI + list APIs (classes, subjects, timetable, attendance, exams)
- [ ] Full CRUD + MySQL persistence
- [ ] Report cards (PDF)
- [ ] Parent portal: reports per child

## Phase 3 — Finance

- [x] Invoices + payments (demo)
- [ ] Fee structures, expenses, Excel export

## Phase 4 — Boarding, health, security

- [x] Module UI + list APIs (dorms, allocations, records, visits, gate passes, visitors)
- [x] Full in-app CRUD (role-based) for all catalog modules
- [ ] MySQL persistence + movement log + clearance integration

## Phase 5 — Transport, kitchen, discipline

- [x] Module UI + list APIs + CRUD (vehicles, routes, meals, inventory, discipline cases)
- [ ] Live GPS / pickup tracking

## Phase 6 — Realtime & notifications

- [ ] WebSocket channel for approvals and dashboards
- [ ] Redis pub/sub bridge
- [ ] FCM push (structure exists)
- [ ] SMS / email provider adapters

## Phase 7 — Serverpod migration (optional)

- [ ] `serverpod create` project with shared models
- [ ] Generated clients for Flutter
- [ ] Replace custom routes incrementally

## Phase 8 — Production hardening

- [ ] TLS, secrets management, CI/CD
- [ ] Audit logging to MySQL
- [ ] Backup and monitoring
- [ ] Multi-school tenancy (if required)

## Module ↔ route map

| Module | Route | API prefix |
|--------|-------|------------|
| Dashboard | `/dashboard` | `/api/v1/dashboard/*` |
| Students | `/students` | `/api/v1/students` |
| Academics | `/academics` | (planned) |
| Finance | `/finance` | `/api/v1/finance/*` |
| Workflow | `/workflow` | `/api/v1/workflow/*` |
| Boarding | `/boarding` | (planned) |
| Health | `/health` | (planned) |
| Security | `/security` | (planned) |

## Tanzanian school context

- Supports **boarding** and **day scholar** (`student_type`: `BOARDING` | `DAY_SCHOLAR`)
- Currency display: **TZS**
- Workflow chains match common private-school approval paths (class teacher → boarding/health → administration → security)

---

For questions or priorities, pick a phase and we implement it module-by-module without breaking the working MVP.
