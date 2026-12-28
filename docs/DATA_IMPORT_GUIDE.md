# Data Import Guide — Pilot Schools

## Import center

**Route:** `/import` (also linked from Settings center)

| Entity | Format | API | Rollback |
|--------|--------|-----|----------|
| Students | Excel `.xlsx` | `POST /api/v1/students/batch-register` | Manual review of created IDs in response |
| Staff | CSV | `POST /api/v1/school/users` | Delete via `DELETE /api/v1/school/users/{id}` |
| Parents | CSV | `POST /api/v1/school/users` (role `parent`) | Same as staff |
| Fee structures | CSV | `POST /api/v1/finance/fee-structures` | Manual (no bulk delete API) |
| Classes | Wizard | `/system-owner/schools/create` | N/A |

## Students (Excel)

1. Go to **Students → Batch registration** (`/students/batch`)
2. Download template
3. Fill required columns: `firstName`, `lastName`, `className`, `streamName`, `academicYear`, `studentType`
4. Include parent contact columns for guardian records on student profile
5. Upload → review created/failed/skipped counts and row errors

**Note:** Batch import creates **student records**; parent portal accounts require separate parent CSV import and child linking.

## Staff (CSV)

Template columns: `email`, `fullName`, `role`, `temporaryPassword`

```
email,fullName,role,temporaryPassword
teacher@example.edu,Sample Teacher,classTeacher,ChangeMeNow1!
```

Valid roles: any `ErpRole` except `administration` / `superAdmin` via this endpoint.

## Parents (CSV)

```
email,fullName,temporaryPassword
parent@example.edu,Sample Parent,ChangeMeNow1!
```

After import, link children through student admission data or admin assignment workflows.

## Fee structures (CSV)

Requires `USE_MYSQL_REPOSITORIES=true`.

```
name,amountTzs,termLabel,className,studentType
Form 1 Day fees,1200000,Term I,Form 1,DAY_SCHOLAR
```

## Validation workflow

1. Copy CSV template from import panel
2. Upload → preview first 5 rows
3. Fix validation errors before import
4. Import → review error report
5. Use rollback for staff/parent batches when available

## Pilot recommended order

1. School structure (system owner wizard)
2. Academic year (academic master)
3. Staff CSV
4. Student Excel batch
5. Parent CSV
6. Fee structures CSV
7. Billing run (accounts module)
