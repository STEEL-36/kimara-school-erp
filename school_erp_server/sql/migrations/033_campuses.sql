-- Multi-campus hierarchy within school tenant (preserves school_id isolation).
CREATE TABLE IF NOT EXISTS campuses (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  name VARCHAR(191) NOT NULL,
  code VARCHAR(32) NULL,
  address TEXT NULL,
  is_main TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_campuses_school (school_id)
);

ALTER TABLE students ADD COLUMN campus_id VARCHAR(64) NULL;
CREATE INDEX idx_students_campus ON students (campus_id);
