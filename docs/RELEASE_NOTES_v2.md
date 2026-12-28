# Release Notes — v2 Single School

## Highlights

- **Single institution model** — one school, two academic units (Lower + Secondary)
- **Institution Director** replaces multi-school School Director concept
- **Academic Unit Badge** in shell (replaces school selector)
- **Teacher Allocation Center** at `/academics/teacher-allocation`
- **Marks pipeline** — teacher submit → HOD queue → academic approval → results → report cards
- **Parent portal** — children show academic unit, attendance, fees, report cards
- **New dashboards:** Lower/Secondary academic + headmaster dashboards

## Breaking changes

- `POST /api/v1/auth/switch-school` deprecated (returns error message)
- New: `POST /api/v1/auth/switch-academic-unit` with `{ "academicUnit": "LOWER" }`
- JWT: `institutionId`, `activeAcademicUnit` (legacy `schoolIds` still readable from old tokens)

## New roles

`institutionDirector`, `headmasterLower`, `headmasterSecondary`, `academicMasterLower`, `academicMasterSecondary`, `teacherLower`, `teacherSecondary`

## Platforms

Flutter app supports Web, Android, iOS, Windows, macOS, Linux (single codebase).
