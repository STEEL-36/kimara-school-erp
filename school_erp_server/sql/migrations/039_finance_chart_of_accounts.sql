-- Chart of accounts + attendance source tracking
CREATE TABLE IF NOT EXISTS finance_accounts (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  account_code VARCHAR(32) NOT NULL,
  account_name VARCHAR(128) NOT NULL,
  account_type ENUM('ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE') NOT NULL,
  normal_balance ENUM('DEBIT', 'CREDIT') NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_fin_acct_school_code (school_id, account_code),
  INDEX idx_fin_acct_school (school_id)
);

ALTER TABLE attendance_records
  ADD COLUMN source VARCHAR(32) NOT NULL DEFAULT 'DAILY' AFTER status;
