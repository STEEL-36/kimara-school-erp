-- Migration 057: Staff material & procurement requisition metadata

ALTER TABLE store_requisitions
  ADD COLUMN requester_name VARCHAR(160) NULL,
  ADD COLUMN notes TEXT NULL,
  ADD COLUMN po_id VARCHAR(64) NULL;
