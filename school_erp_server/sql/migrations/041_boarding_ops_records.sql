-- Boarding operational records (transfers, attendance, welfare, visitors, etc.)
CREATE TABLE IF NOT EXISTS boarding_ops_records (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  record_type VARCHAR(32) NOT NULL,
  payload JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_boarding_ops_school_type (school_id, record_type),
  INDEX idx_boarding_ops_created (created_at)
);
