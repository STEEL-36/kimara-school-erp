-- Segregation of Duties (SoD) for 3-person accounting department:
--   1. Cashier (fee collection, receipts, daily closeout, approved petty cash disbursement)
--   2. Procurement Accountant (vendors, POs, GRNs, supplier invoices, 3-way match, payment vouchers, assets, store)
--   3. Chief Accountant (approvals, voiding/adjustments, bank & control-number reconciliations, GL, payroll, statements)
USE school_erp;

INSERT INTO roles (id, code, name)
VALUES
  (UUID(), 'cashier', 'Cashier'),
  (UUID(), 'procurementAccountant', 'Procurement Accountant'),
  (UUID(), 'chiefAccountant', 'Chief Accountant')
ON DUPLICATE KEY UPDATE name = VALUES(name);

CREATE TABLE IF NOT EXISTS role_permissions (
  id VARCHAR(64) PRIMARY KEY,
  role_code VARCHAR(64) NOT NULL,
  permission_key VARCHAR(96) NOT NULL,
  scope_note VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_role_permission (role_code, permission_key),
  INDEX idx_role_perm_code (role_code)
);

INSERT INTO role_permissions (id, role_code, permission_key, scope_note)
VALUES
  (UUID(), 'cashier', 'finance.fees.collect', 'Issue student fee receipts (cash/bank slip/mobile/cheque/control number)'),
  (UUID(), 'cashier', 'finance.fees.view_balances', 'View student fee balances and arrears'),
  (UUID(), 'cashier', 'finance.petty_cash.disburse', 'Disburse petty cash strictly against approved vouchers'),
  (UUID(), 'cashier', 'finance.reports.daily_cash', 'Generate daily cash collection closeout reports'),
  (UUID(), 'cashier', 'finance.receipts.request_void', 'Submit receipt void requests for Chief Accountant approval'),

  (UUID(), 'procurementAccountant', 'procurement.vendors.manage', 'Create and update supplier/vendor profiles'),
  (UUID(), 'procurementAccountant', 'procurement.po.manage', 'Create, edit, and submit Purchase Orders'),
  (UUID(), 'procurementAccountant', 'procurement.grn.record', 'Record Goods Received Notes against Purchase Orders'),
  (UUID(), 'procurementAccountant', 'procurement.invoices.match', 'Record supplier/utility invoices and perform 3-way match'),
  (UUID(), 'procurementAccountant', 'accounting.vouchers.prepare', 'Prepare and submit payment vouchers for approval'),
  (UUID(), 'procurementAccountant', 'assets.register.manage', 'Register and maintain fixed assets & store inventory'),

  (UUID(), 'chiefAccountant', 'procurement.po.decide', 'Approve or reject submitted Purchase Orders (non-self)'),
  (UUID(), 'chiefAccountant', 'accounting.vouchers.decide_pay', 'Approve/reject payment vouchers and authorize payouts (non-self)'),
  (UUID(), 'chiefAccountant', 'accounting.petty_cash.decide', 'Create/approve/reject petty cash vouchers'),
  (UUID(), 'chiefAccountant', 'finance.fees.manage_structures', 'Manage fee structures, billing runs, and scholarships/waivers'),
  (UUID(), 'chiefAccountant', 'finance.receipts.void_decide', 'Approve/reject receipt voiding and post reversing entries'),
  (UUID(), 'chiefAccountant', 'accounting.reconcile', 'Perform and persist bank & control-number reconciliations'),
  (UUID(), 'chiefAccountant', 'accounting.gl.post', 'Post general ledger journal entries and close statements'),
  (UUID(), 'chiefAccountant', 'hr.payroll.manage', 'Manage staff payroll and statutory deductions (PAYE, NSSF, WCF, SDL)')
ON DUPLICATE KEY UPDATE scope_note = VALUES(scope_note);

ALTER TABLE payments
  MODIFY COLUMN method ENUM('CASH', 'BANK', 'MOBILE_MONEY', 'CARD', 'CHEQUE') NOT NULL DEFAULT 'CASH',
  ADD COLUMN control_number VARCHAR(64) NULL,
  ADD COLUMN status VARCHAR(32) NOT NULL DEFAULT 'POSTED',
  ADD COLUMN void_requested_by VARCHAR(64) NULL,
  ADD COLUMN void_requested_at DATETIME NULL,
  ADD COLUMN void_approved_by VARCHAR(64) NULL,
  ADD COLUMN void_approved_at DATETIME NULL,
  ADD COLUMN void_reason VARCHAR(255) NULL;

ALTER TABLE procurement_orders
  ADD COLUMN vendor_id VARCHAR(64) NULL,
  ADD COLUMN submitted_by VARCHAR(64) NULL,
  ADD COLUMN submitted_at DATETIME NULL,
  ADD COLUMN approved_by VARCHAR(64) NULL,
  ADD COLUMN approved_at DATETIME NULL,
  ADD COLUMN rejected_reason VARCHAR(255) NULL;

CREATE TABLE IF NOT EXISTS vendors (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  vendor_code VARCHAR(48) NOT NULL,
  name VARCHAR(160) NOT NULL,
  tin_number VARCHAR(48) NULL,
  vrn_number VARCHAR(48) NULL,
  contact_person VARCHAR(120) NULL,
  phone VARCHAR(48) NULL,
  email VARCHAR(160) NULL,
  bank_name VARCHAR(120) NULL,
  bank_account VARCHAR(64) NULL,
  category VARCHAR(64) NOT NULL DEFAULT 'GENERAL',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_by VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_vendors_school (school_id, is_active)
);

CREATE TABLE IF NOT EXISTS goods_received_notes (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  grn_number VARCHAR(64) NOT NULL,
  po_id VARCHAR(64) NOT NULL,
  vendor_id VARCHAR(64) NULL,
  vendor_name VARCHAR(160) NOT NULL,
  received_by VARCHAR(64) NOT NULL,
  delivery_note_ref VARCHAR(96) NULL,
  items_json JSON NOT NULL,
  total_received_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  notes VARCHAR(255) NULL,
  received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_grn_school_po (school_id, po_id)
);

CREATE TABLE IF NOT EXISTS supplier_invoices (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  invoice_number VARCHAR(64) NOT NULL,
  po_id VARCHAR(64) NULL,
  grn_id VARCHAR(64) NULL,
  vendor_id VARCHAR(64) NULL,
  vendor_name VARCHAR(160) NOT NULL,
  amount_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  tax_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  due_date VARCHAR(32) NULL,
  three_way_match_status VARCHAR(32) NOT NULL DEFAULT 'UNMATCHED',
  match_notes VARCHAR(255) NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'RECORDED',
  recorded_by VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_sup_inv_school (school_id, status)
);

CREATE TABLE IF NOT EXISTS payment_vouchers (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  voucher_number VARCHAR(64) NOT NULL,
  supplier_invoice_id VARCHAR(64) NULL,
  po_id VARCHAR(64) NULL,
  grn_id VARCHAR(64) NULL,
  payee_name VARCHAR(160) NOT NULL,
  amount_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  payment_method VARCHAR(32) NOT NULL DEFAULT 'BANK_TRANSFER',
  expense_account_code VARCHAR(32) NOT NULL DEFAULT '5200',
  description VARCHAR(255) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
  prepared_by VARCHAR(64) NOT NULL,
  prepared_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  approved_by VARCHAR(64) NULL,
  approved_at DATETIME NULL,
  rejected_reason VARCHAR(255) NULL,
  paid_by VARCHAR(64) NULL,
  paid_at DATETIME NULL,
  payout_reference VARCHAR(96) NULL,
  INDEX idx_pv_school_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS petty_cash_vouchers (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  voucher_number VARCHAR(64) NOT NULL,
  payee_name VARCHAR(160) NOT NULL,
  purpose VARCHAR(255) NOT NULL,
  amount_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  expense_account_code VARCHAR(32) NOT NULL DEFAULT '5200',
  status VARCHAR(32) NOT NULL DEFAULT 'PENDING_APPROVAL',
  requested_by VARCHAR(64) NOT NULL,
  requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  approved_by VARCHAR(64) NULL,
  approved_at DATETIME NULL,
  rejected_reason VARCHAR(255) NULL,
  disbursed_by VARCHAR(64) NULL,
  disbursed_at DATETIME NULL,
  receipt_reference VARCHAR(96) NULL,
  INDEX idx_pcv_school_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS bank_reconciliations (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  reconciliation_type VARCHAR(32) NOT NULL DEFAULT 'BANK',
  account_name VARCHAR(120) NOT NULL,
  statement_date VARCHAR(32) NOT NULL,
  statement_balance_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  ledger_balance_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  variance_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  matched_count INT NOT NULL DEFAULT 0,
  unmatched_count INT NOT NULL DEFAULT 0,
  matched_references_json JSON NOT NULL,
  unmatched_items_json JSON NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'RECONCILED',
  reconciled_by VARCHAR(64) NOT NULL,
  reconciled_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_bank_rec_school_date (school_id, statement_date)
);
