-- Permanent per-student bank control numbers + duplicate-safe bank statement installment import log.
USE school_erp;

ALTER TABLE students
  ADD COLUMN bank_control_number VARCHAR(64) NULL,
  ADD UNIQUE KEY uq_students_bank_control (school_id, bank_control_number);

ALTER TABLE payments
  ADD COLUMN bank_reference VARCHAR(96) NULL,
  ADD UNIQUE KEY uq_payments_bank_ref (bank_reference);

CREATE TABLE IF NOT EXISTS bank_statement_imports (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  imported_by VARCHAR(64) NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  total_rows INT NOT NULL DEFAULT 0,
  posted_count INT NOT NULL DEFAULT 0,
  duplicate_count INT NOT NULL DEFAULT 0,
  unmatched_count INT NOT NULL DEFAULT 0,
  total_posted_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  summary_json JSON NOT NULL,
  imported_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_bsi_school_time (school_id, imported_at)
);
