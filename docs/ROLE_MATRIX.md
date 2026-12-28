# Role Matrix — Single School v2

## Platform

| Role | Scope |
|------|--------|
| `superAdmin` | Full platform (legacy system owner) |

## Institution (shared)

| Role | Access |
|------|--------|
| `institutionDirector` / `schoolDirector` | Institution-wide executive |
| `administration` | Settings, audit, final approvals |
| `hrStaff` | HR + teacher allocation origin |
| `accountsStaff` | Finance |
| `parent` | Linked children only |

## Academic — Lower

| Role | Unit filter |
|------|-------------|
| `headmasterLower` | LOWER |
| `academicMasterLower` | LOWER |
| `teacherLower` | LOWER |
| `classTeacher` / `subjectTeacher` | Per assignment |

## Academic — Secondary

| Role | Unit filter |
|------|-------------|
| `headmasterSecondary` | SECONDARY |
| `academicMasterSecondary` | SECONDARY |
| `teacherSecondary` | SECONDARY |

## Legacy aliases (still valid)

`headmaster`, `academicMaster`, `teacher` — map to unit via `user_academic_unit_assignments` or role suffix.

## Shared operations (no unit filter)

Boarding, Transport, Health, Security, Communication, Admissions, Student Registry, Reporting.

See `school_erp_server/lib/src/services/rbac_service.dart` for enforcement.
