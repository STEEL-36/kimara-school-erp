# API Reference

Base URL: `https://api.yourschool.tz` (production) or `http://127.0.0.1:8080` (local)

## Authentication

| Method | Path | Body |
|--------|------|------|
| POST | `/api/v1/auth/login` | `{ email, password, mfaCode? }` |
| POST | `/api/v1/auth/refresh` | `{ refreshToken }` |
| POST | `/api/v1/auth/logout` | `{ refreshToken }` |
| POST | `/api/v1/auth/change-password` | `{ currentPassword, newPassword }` |

**Headers:** `Authorization: Bearer <accessToken>`

## Health

| Method | Path |
|--------|------|
| GET | `/health/live` |
| GET | `/health/ready` |
| GET | `/health` |

## Dashboards

| Method | Path | Role |
|--------|------|------|
| GET | `/api/v1/dashboard/admin` | Administration |
| GET | `/api/v1/dashboard/headmaster` | Headmaster |
| GET | `/api/v1/dashboard/academic-master` | Academic master |
| GET | `/api/v1/school-director/dashboard` | School director |
| GET | `/api/v1/parent/dashboard` | Parent |

## Students

| Method | Path |
|--------|------|
| GET | `/api/v1/students` |
| GET | `/api/v1/students/{id}` |
| GET | `/api/v1/students/{id}/360` |

## Workflow

| Method | Path |
|--------|------|
| GET | `/api/v1/workflow/requests` |
| POST | `/api/v1/workflow/actions` |
| GET | `/api/v1/workflow/timeline` |
| GET | `/api/v1/workflow/analytics` |
| GET | `/api/v1/workflow/audit/export` |

## Settings

| Method | Path |
|--------|------|
| GET/PUT | `/api/v1/settings/workflow-policy` |
| GET/PUT | `/api/v1/settings/sla-profiles` |

## Audit

| Method | Path | Query |
|--------|------|-------|
| GET | `/api/v1/audit/events` | `limit`, `actorUserId`, `action`, `resourceType`, `schoolId` |

## Parent portal

| Method | Path |
|--------|------|
| GET | `/api/v1/parent/children` |
| GET | `/api/v1/parent/dashboard` |
| GET | `/api/v1/parent/students/{id}/attendance` |
| GET | `/api/v1/parent/students/{id}/fees` |
| GET | `/api/v1/parent/students/{id}/academics` |

## Reports / export

| Method | Path |
|--------|------|
| GET | `/api/v1/school-director/reports/export` |
| GET | `/api/v1/headmaster/reports/export` |
| GET | `/api/v1/hr/reports/export` |

## Finance

| Method | Path |
|--------|------|
| GET | `/api/v1/finance/invoices` |
| POST | `/api/v1/finance/payments` |

## Teacher qualifications (HR)

| Method | Path | Notes |
|--------|------|-------|
| GET | `/api/v1/hr/employees/{id}/teacher-qualifications` | Profile + subject rows |
| POST | `/api/v1/hr/employees/{id}/teacher-qualifications` | Update profile or add subject (`subjectName`) |
| DELETE | `/api/v1/hr/employees/{id}/teacher-qualifications/{qualId}` | Remove qualified subject |

## Teacher allocation (Academic Master)

| Method | Path | Notes |
|--------|------|-------|
| GET | `/api/v1/academics/teachers/allocations` | Filters: `teacher`, `subject`, `class`, `stream`, `academicYear`, `term` |
| POST | `/api/v1/academics/teachers/allocations` | Create; `forceOverride` + `overrideReason` for limits |
| POST | `/api/v1/academics/teachers/allocations/validate` | Qualification check before allocate |
| GET | `/api/v1/academics/teachers/workload/{teacherId}` | Weekly periods, classes, streams |
| GET | `/api/v1/academics/teachers/allocation-analytics` | Workload distribution, gaps |
| POST | `/api/v1/academics/teachers/sync-timetable` | Body: `{ timetableId, academicYear?, term? }` |
| GET | `/api/v1/academics/teachers/timetable-conflicts` | Query: `timetableId` |
| GET | `/api/v1/academics/classes/subject-teachers` | Query: `className`, `streamName` — Student 360 |

Full contract: [API_CONTRACT.md](../API_CONTRACT.md) at repository root.
