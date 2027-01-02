-- Migration 056: Core finance controls, cashier closeouts, and AR credit/refund workflows

CREATE TABLE IF NOT EXISTS finance_cash_closeouts (
  id VARCHAR(64) NOT NULL PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  cashier_id VARCHAR(64) NOT NULL,
  closeout_date VARCHAR(20) NOT NULL,
  expected_cash_tzs DECIMAL(18, 2) NOT NULL DEFAULT 0,
  counted_cash_tzs DECIMAL(18, 2) NOT NULL DEFAULT 0,
  variance_tzs DECIMAL(18, 2) NOT NULL DEFAULT 0,
  status VARCHAR(32) NOT NULL DEFAULT 'PENDING_APPROVAL',
  notes TEXT NULL,
  reviewed_by VARCHAR(64) NULL,
  review_notes TEXT NULL,
  reviewed_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_cash_closeout_school (school_id, closeout_date, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS finance_credit_refunds (
  id VARCHAR(64) NOT NULL PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  target_student_id VARCHAR(64) NULL,
  credit_type VARCHAR(32) NOT NULL DEFAULT 'REFUND',
  amount_tzs DECIMAL(18, 2) NOT NULL,
  reason TEXT NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'PENDING_APPROVAL',
  requested_by VARCHAR(64) NOT NULL,
  decided_by VARCHAR(64) NULL,
  decision_notes TEXT NULL,
  decided_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_credit_refund_school (school_id, status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
