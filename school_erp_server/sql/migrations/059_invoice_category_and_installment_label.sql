-- Migration 059: Store fee category (Tuition/Boarding/Transport/Other) & installment label on each invoice

ALTER TABLE invoices
  ADD COLUMN fee_category VARCHAR(32) NULL,
  ADD COLUMN installment_label VARCHAR(160) NULL;
