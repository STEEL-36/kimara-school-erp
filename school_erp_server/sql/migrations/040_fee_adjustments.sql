CREATE TABLE IF NOT EXISTS fee_adjustments (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id CHAR(36) NOT NULL,
  adjustment_type VARCHAR(32) NOT NULL,
  amount_tzs DECIMAL(14, 2) NOT NULL,
  reason VARCHAR(512) NOT NULL DEFAULT '',
  status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_fee_adj_school (school_id),
  INDEX idx_fee_adj_student (student_id),
  CONSTRAINT fk_fee_adj_student FOREIGN KEY (student_id) REFERENCES students(id)
);
