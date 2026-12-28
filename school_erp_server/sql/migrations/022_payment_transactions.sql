-- M-Pesa / mobile money payment transactions
USE school_erp;

CREATE TABLE IF NOT EXISTS payment_transactions (
  id CHAR(36) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  invoice_id CHAR(36) NOT NULL,
  amount DECIMAL(14,2) NOT NULL,
  phone VARCHAR(32) NOT NULL,
  provider VARCHAR(32) NOT NULL DEFAULT 'MPESA',
  status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
  checkout_request_id VARCHAR(128) NULL,
  mpesa_receipt VARCHAR(64) NULL,
  initiated_by_user_id VARCHAR(64) NOT NULL,
  error_message TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at DATETIME NULL,
  INDEX idx_pay_tx_school_status (school_id, status),
  INDEX idx_pay_tx_invoice (invoice_id),
  INDEX idx_pay_tx_checkout (checkout_request_id)
);
