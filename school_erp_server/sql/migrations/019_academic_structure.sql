-- Academic structure (school-scoped, JSON payloads for flexible entities)
USE school_erp;

CREATE TABLE IF NOT EXISTS academic_records (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  record_type VARCHAR(64) NOT NULL,
  status VARCHAR(32) NULL,
  ref_id VARCHAR(64) NULL,
  payload_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL,
  INDEX idx_acad_school_type (school_id, record_type),
  INDEX idx_acad_school_status (school_id, record_type, status),
  INDEX idx_acad_ref (school_id, record_type, ref_id)
);
