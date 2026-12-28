# Migration Report — Single School Refactor

## File

`school_erp_server/sql/migrations/037_single_school_refactor.sql`

> Note: Migrations 035–036 already existed; single-school migration is **037**.

## Actions

1. Created `academic_units` — seeded LOWER, SECONDARY
2. Consolidated all `school_id` values to `sch-1`
3. Created `user_academic_unit_assignments`
4. Added `academic_unit`, `division`, `boarding_status` to `students`
5. Added `academic_unit` to academic records, staff assignments, teacher tables
6. Archived extra schools to `_migration_037_school_archive`
7. Removed dedicated deployment rows for non-primary schools

## Data mapping

- PRE / PRIMARY class names → `division` PRE or PRIMARY → `academic_unit` LOWER
- Form classes → `division` SECONDARY → `academic_unit` SECONDARY
- BOARDING student type → `boarding_status` BOARDING

## Rollback

Manual steps documented at bottom of migration SQL.

## Post-migration

- Run application with updated JWT (institution-only tokens)
- Re-assign academic staff to units via `user_academic_unit_assignments`
- Verify teacher allocations include `academicUnit`
