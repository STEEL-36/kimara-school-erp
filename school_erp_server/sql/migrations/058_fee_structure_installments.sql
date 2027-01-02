-- Migration 058: Chief Accountant installment plans, Boarding vs Day differentiation, and extra charges (e.g. Transport)

ALTER TABLE fee_structures
  ADD COLUMN charge_type VARCHAR(32) NOT NULL DEFAULT 'TUITION',
  ADD COLUMN installment_count INT NOT NULL DEFAULT 1,
  ADD COLUMN requires_transport TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN installments_json LONGTEXT NULL;
