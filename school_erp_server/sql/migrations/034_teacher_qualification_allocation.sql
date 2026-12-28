-- Teacher qualifications and allocation audit (school-scoped tenant isolation).
USE school_erp;

CREATE TABLE IF NOT EXISTS teacher_subject_qualifications (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  teacher_id VARCHAR(64) NOT NULL,
  subject_id VARCHAR(64) NOT NULL,
  subject_name VARCHAR(191) NOT NULL,
  level VARCHAR(32) NOT NULL DEFAULT 'SECONDARY',
  is_primary_subject TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_tsq_school_teacher (school_id, teacher_id),
  INDEX idx_tsq_school_subject (school_id, subject_id),
  UNIQUE KEY uq_tsq_teacher_subject (school_id, teacher_id, subject_id)
);

CREATE TABLE IF NOT EXISTS teacher_workload_summary (
  school_id VARCHAR(64) NOT NULL,
  teacher_id VARCHAR(64) NOT NULL,
  academic_year VARCHAR(32) NOT NULL DEFAULT '',
  term VARCHAR(32) NOT NULL DEFAULT '',
  weekly_periods INT NOT NULL DEFAULT 0,
  class_count INT NOT NULL DEFAULT 0,
  stream_count INT NOT NULL DEFAULT 0,
  allocation_count INT NOT NULL DEFAULT 0,
  status VARCHAR(16) NOT NULL DEFAULT 'OK',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (school_id, teacher_id, academic_year, term),
  INDEX idx_workload_school_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS allocation_audit (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  actor_user_id VARCHAR(64) NOT NULL,
  action VARCHAR(32) NOT NULL,
  allocation_id VARCHAR(64) NULL,
  teacher_id VARCHAR(64) NULL,
  subject_name VARCHAR(191) NULL,
  class_name VARCHAR(64) NULL,
  stream_name VARCHAR(64) NULL,
  details_json JSON NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_alloc_audit_school (school_id, created_at),
  INDEX idx_alloc_audit_teacher (school_id, teacher_id)
);
