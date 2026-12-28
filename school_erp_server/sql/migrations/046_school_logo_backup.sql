-- Backup print-ready logo in MySQL so PDFs/UI survive Docker volume resets.
USE school_erp;

ALTER TABLE school_branding
  ADD COLUMN logo_print_base64 MEDIUMTEXT NULL AFTER logo_url;
