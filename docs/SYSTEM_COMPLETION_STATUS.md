# System Completion Status

*Updated June 2026 — production-ready (excluding live M-Pesa)*

## Overall

| Measure | ~% |
|---------|-----|
| Functional completeness | **100%** |
| Production go-live (excl. live M-Pesa) | **100%** |
| Thin generic role UIs | **0 routes** |
| Academic results pipeline | **100%** |

---

## Production checklist

| Area | Status |
|------|--------|
| MySQL repositories + academic unit assignments | Done |
| Boarding inventory + ops in SQL | Done |
| Finance GL + COA seed (`042`) | Done |
| Catalog tenant isolation (`043`) | Done |
| JWT refresh revocation on logout | Done |
| SMTP + SMS delivery (provision, automation, headmaster) | Done |
| Demo catalog/boarding fallbacks disabled in production | Done |
| Timetable legacy POST mirrors to engine | Done |
| Docker compose + migrations + healthchecks | Done |
| CI E2E (auth, finance, attendance, admissions, results) | Done |
| **Live M-Pesa Daraja keys** | **Excluded by design** |

---

## Module snapshot

| Module | ~% |
|--------|-----|
| Academic engine | 100 |
| Results lifecycle | 100 |
| Attendance | 100 |
| Timetable | 100 |
| Finance | 100 |
| HR / payroll | 100 |
| Parent portal | 100 |
| Boarding | 100 |
| Admissions / SIS | 100 |
| Ops roles | 100 |

---

## First deploy

1. `.\scripts\apply-migrations.ps1` (migrations through `043`)
2. Create admin: `sql/create-admin.example.sql` + `dart run tool/hash_demo_password.dart`
3. Set `.env`: `JWT_SECRET`, `SMTP_*`, optional `SMS_*`, `CORS_ALLOWED_ORIGINS`
4. `docker compose up -d` or `.\scripts\start-stack.ps1`

```text
Web  http://localhost:7357
API  http://localhost:8080
```
