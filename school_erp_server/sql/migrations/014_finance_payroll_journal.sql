-- Payroll journal entries (finance integration for HR module)
CREATE TABLE IF NOT EXISTS finance_journal_entries (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  reference_type VARCHAR(32) NOT NULL,
  reference_id VARCHAR(64) NOT NULL,
  description VARCHAR(255) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'POSTED',
  posted_by_user_id VARCHAR(64) NULL,
  posted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_fin_je_school (school_id),
  INDEX idx_fin_je_ref (reference_type, reference_id)
);

CREATE TABLE IF NOT EXISTS finance_journal_lines (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  journal_entry_id VARCHAR(64) NOT NULL,
  account_code VARCHAR(32) NOT NULL,
  debit DECIMAL(14,2) NOT NULL DEFAULT 0,
  credit DECIMAL(14,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (journal_entry_id) REFERENCES finance_journal_entries(id) ON DELETE CASCADE
);
