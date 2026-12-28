# Academic Structure

## Institution

One school: **Dello Institution** (`sch-1`).

## Academic units

### Lower School (`LOWER`)

- **Divisions:** PRE, PRIMARY
- **Shared operations:** One academic office, one headmaster role (`headmasterLower`), shared teacher pool for Pre + Primary
- **Transfers:** PRE → PRIMARY (within LOWER)

### Secondary School (`SECONDARY`)

- **Division:** SECONDARY (Form 1–6)
- **Independent operations:** Separate academic office, headmaster (`headmasterSecondary`), teachers, timetable, exams, results
- **Transfers:** PRIMARY → SECONDARY (promotion / transfer with history preserved)

## Division → unit mapping

| Division | Academic Unit |
|----------|---------------|
| PRE | LOWER |
| PRIMARY | LOWER |
| SECONDARY | SECONDARY |

## Student fields

- `division` — PRE | PRIMARY | SECONDARY
- `academic_unit` — LOWER | SECONDARY (derived from division)
- `class`, `stream` — placement within unit
- `boarding_status` — BOARDING | DAY

## Roles (academic)

| Role | Unit |
|------|------|
| `headmasterLower` | LOWER |
| `headmasterSecondary` | SECONDARY |
| `academicMasterLower` | LOWER |
| `academicMasterSecondary` | SECONDARY |
| `teacherLower` | LOWER |
| `teacherSecondary` | SECONDARY |

Teachers cannot hold assignments in both units simultaneously.
