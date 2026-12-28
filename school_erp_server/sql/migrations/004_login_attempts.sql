-- Run on existing databases:
-- mysql -u user -p school_erp < sql/migrations/004_login_attempts.sql
USE school_erp;

CREATE TABLE IF NOT EXISTS login_attempts (
  lock_key VARCHAR(255) PRIMARY KEY,
  failure_count INT NOT NULL DEFAULT 0,
  first_failure_at DATETIME NULL,
  last_failure_at DATETIME NULL,
  lock_until DATETIME NULL,
  updated_at DATETIME NOT NULL
);
