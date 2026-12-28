-- Single-school model: academic units (LOWER / SECONDARY) + schema columns.
-- One-time data moves that forced school_id='sch-1' were applied historically and
-- are intentionally omitted so re-runs do not overwrite real tenants.
USE school_erp;

-- ---------------------------------------------------------------------------
-- Academic units (system reference data, not demo tenants)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS academic_units (
  id CHAR(36) PRIMARY KEY,
  code VARCHAR(16) NOT NULL UNIQUE,
  name VARCHAR(128) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT IGNORE INTO academic_units (id, code, name) VALUES
  ('au-lower', 'LOWER', 'Lower School (Pre + Primary)'),
  ('au-secondary', 'SECONDARY', 'Secondary School');

-- ---------------------------------------------------------------------------
-- User academic unit assignments
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_academic_unit_assignments (
  user_id CHAR(36) NOT NULL,
  academic_unit VARCHAR(16) NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE',
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, academic_unit),
  INDEX idx_uau_unit (academic_unit, status),
  CONSTRAINT fk_uau_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- Students: academic_unit + division + boarding_status
-- ---------------------------------------------------------------------------
ALTER TABLE students ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE students ADD COLUMN division VARCHAR(16) NULL AFTER academic_unit;
ALTER TABLE students ADD COLUMN boarding_status VARCHAR(16) NULL AFTER division;

UPDATE students SET division = CASE
  WHEN LOWER(class_name) LIKE '%pre%' OR LOWER(class_name) LIKE '%nursery%' OR LOWER(class_name) LIKE '%baby%' THEN 'PRE'
  WHEN LOWER(class_name) LIKE '%std%' OR LOWER(class_name) LIKE '%standard%' OR LOWER(class_name) REGEXP '^[1-7]$' THEN 'PRIMARY'
  WHEN LOWER(class_name) LIKE '%form%' OR LOWER(class_name) REGEXP '^form[[:space:]]*[1-6]' THEN 'SECONDARY'
  ELSE 'PRIMARY'
END
WHERE division IS NULL;

UPDATE students SET academic_unit = CASE
  WHEN division IN ('PRE', 'PRIMARY') THEN 'LOWER'
  WHEN division = 'SECONDARY' THEN 'SECONDARY'
  ELSE 'LOWER'
END
WHERE academic_unit IS NULL;

UPDATE students SET boarding_status = CASE
  WHEN student_type = 'BOARDING' THEN 'BOARDING'
  ELSE 'DAY'
END
WHERE boarding_status IS NULL;

ALTER TABLE students MODIFY academic_unit VARCHAR(16) NOT NULL DEFAULT 'LOWER';
ALTER TABLE students ADD INDEX IF NOT EXISTS idx_students_academic_unit (school_id, academic_unit, class_name);

-- ---------------------------------------------------------------------------
-- Academic records / staff / audit columns (schema only)
-- ---------------------------------------------------------------------------
ALTER TABLE academic_records ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
UPDATE academic_records SET academic_unit = 'LOWER' WHERE academic_unit IS NULL;
ALTER TABLE academic_records ADD INDEX IF NOT EXISTS idx_acad_unit_type (academic_unit, record_type);

ALTER TABLE staff_class_assignments ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE staff_subject_assignments ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE teacher_subject_qualifications ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE teacher_workload_summary ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE allocation_audit ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE subject_teacher_records ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;
ALTER TABLE audit_events ADD COLUMN academic_unit VARCHAR(16) NULL AFTER school_id;

CREATE TABLE IF NOT EXISTS _migration_037_school_archive (
  id VARCHAR(64) NOT NULL,
  name VARCHAR(255) NULL,
  code VARCHAR(64) NULL,
  status VARCHAR(32) NULL,
  created_at DATETIME NULL
);
