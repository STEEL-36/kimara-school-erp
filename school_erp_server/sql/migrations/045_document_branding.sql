-- Document branding: admission forms, staff forms, gate passes
USE school_erp;

ALTER TABLE school_branding
  ADD COLUMN document_branding_json JSON NULL AFTER terms_url;
