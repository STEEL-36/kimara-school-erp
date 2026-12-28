-- Subject teacher operational records (scheme, assessments, marks, etc.)
USE school_erp;

CREATE TABLE IF NOT EXISTS subject_teacher_records (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  record_type VARCHAR(64) NOT NULL,
  status VARCHAR(32) NULL,
  ref_id VARCHAR(128) NULL,
  payload_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL,
  INDEX idx_str_user_school_type (user_id, school_id, record_type),
  INDEX idx_str_user_ref (user_id, record_type, ref_id)
);
