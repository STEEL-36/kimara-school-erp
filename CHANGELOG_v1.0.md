# Changelog — Version 1.0.0

**Release date:** Pilot go-live target 2026-Q2  
**Codename:** Dello School ERP v1.0

---

## Version history

| Version | Date | Milestone |
|---------|------|-----------|
| 0.1–0.5 | 2025–2026 | Core modules, workflow engine, RBAC |
| 1.0.0-rc1 | 2026-06 | Release candidate — enterprise UX + productization |
| 1.0.0 | TBD | First pilot school production |

---

## Resolved issues (v1.0.0-rc1)

- Parent portal generic API stubs replaced with dedicated provider-backed pages
- Enterprise settings, compliance, and executive command centers
- Adaptive cross-platform layouts (mobile/tablet/desktop)
- JWT strict mode with MySQL persistence
- MFA login flow and session revocation
- Student batch Excel registration
- Audit tenant scoping (`032_audit_school_id`)
- Connection recovery banner and Dio retry
- Backup script container name alignment
- Broken reporting hub workflow audit link

---

## Known issues (v1.0.0)

| ID | Issue | Workaround |
|----|-------|------------|
| KI-01 | Parent CSV import does not auto-link children | Link via student data / admin workflow |
| KI-02 | XLSX report export is CSV bytes | Label as CSV in UI |
| KI-03 | Docker image may bake `.env` | Inject secrets at runtime (see deployment report) |
| KI-04 | Redis provisioned but unused | Omit from production compose |
| KI-05 | 2000-row parent import is slow | Batch in off-peak windows |
| KI-06 | Native app store binaries not published | Web + PWA for pilot |
| KI-07 | Fee structure import has no rollback API | Test on staging first |

---

## Risk register (summary)

See [docs/TOP_REMAINING_RISKS.md](docs/TOP_REMAINING_RISKS.md)

---

## Release notes

### For schools

Dello School ERP v1.0 delivers a unified platform for boarding and day schools in Tanzania: admissions, academics, attendance, finance, boarding, health, transport, parent portal, and multi-stage workflows — with executive dashboards and compliance auditing.

### For administrators

- **Settings center** at `/settings`
- **Data import center** at `/import`
- **Onboarding wizard** at `/onboarding`
- **Compliance center** at `/audit`

### For parents

Mobile-first parent portal with attendance, fees, results, leave, and messaging.

### Technical

- Flutter + Dart server + MySQL 8.4
- JWT + MFA + RBAC + multi-school tenancy
- RC1 composite score: 89/100
