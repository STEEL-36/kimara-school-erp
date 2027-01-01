-- Migration 055: Fiscal period locking, object storage metadata, and PII key rotation audit

CREATE TABLE IF NOT EXISTS finance_fiscal_periods (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  period_key VARCHAR(32) NOT NULL,
  start_date VARCHAR(16) NOT NULL,
  end_date VARCHAR(16) NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'OPEN',
  locked_by VARCHAR(64) NULL,
  locked_at DATETIME NULL,
  reopened_by VARCHAR(64) NULL,
  reopened_at DATETIME NULL,
  notes VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_finance_fiscal_period (school_id, period_key),
  INDEX idx_finance_fiscal_dates (school_id, start_date, end_date, status)
);

CREATE TABLE IF NOT EXISTS document_storage_objects (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(128) NULL,
  document_type VARCHAR(64) NOT NULL,
  storage_provider VARCHAR(16) NOT NULL DEFAULT 'LOCAL',
  object_key VARCHAR(512) NOT NULL,
  sha256_hex VARCHAR(64) NOT NULL,
  content_type VARCHAR(128) NOT NULL,
  byte_size BIGINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_doc_storage_school (school_id, student_id)
);

CREATE TABLE IF NOT EXISTS security_key_rotations (
  id VARCHAR(128) PRIMARY KEY,
  key_version VARCHAR(32) NOT NULL,
  rotated_by VARCHAR(64) NOT NULL,
  notes VARCHAR(255) NULL,
  rotated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
