-- Sprint production: MFA, fee billing, message delivery
USE school_erp;

CREATE TABLE IF NOT EXISTS mfa_enrollments (
  user_id VARCHAR(64) PRIMARY KEY,
  method VARCHAR(32) NOT NULL DEFAULT 'totp',
  secret VARCHAR(128) NOT NULL,
  verified TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL
);

CREATE TABLE IF NOT EXISTS fee_structures (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  name VARCHAR(255) NOT NULL,
  class_name VARCHAR(128) NULL,
  student_type VARCHAR(64) NULL,
  amount_tzs DECIMAL(14,2) NOT NULL,
  term_label VARCHAR(64) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_fee_struct_school (school_id)
);

CREATE TABLE IF NOT EXISTS billing_runs (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  fee_structure_id CHAR(36) NOT NULL,
  label VARCHAR(255) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'COMPLETED',
  invoices_created INT NOT NULL DEFAULT 0,
  created_by_user_id VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_billing_school (school_id)
);

CREATE TABLE IF NOT EXISTS message_deliveries (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  channel VARCHAR(32) NOT NULL,
  recipient VARCHAR(255) NOT NULL,
  subject VARCHAR(512) NULL,
  body TEXT NOT NULL,
  status VARCHAR(32) NOT NULL,
  provider VARCHAR(64) NOT NULL,
  error_message TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  sent_at DATETIME NULL,
  INDEX idx_msg_school_status (school_id, status)
);
