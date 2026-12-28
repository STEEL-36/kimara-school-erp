-- Tenant isolation for audit events
-- mysql -u user -p school_erp < sql/migrations/032_audit_school_id.sql
USE school_erp;

ALTER TABLE audit_events
  ADD COLUMN school_id VARCHAR(64) NULL AFTER actor_role;

CREATE INDEX idx_audit_school ON audit_events (school_id);

UPDATE audit_events
SET school_id = JSON_UNQUOTE(JSON_EXTRACT(metadata_json, '$.schoolId'))
WHERE school_id IS NULL
  AND metadata_json IS NOT NULL
  AND JSON_EXTRACT(metadata_json, '$.schoolId') IS NOT NULL;
