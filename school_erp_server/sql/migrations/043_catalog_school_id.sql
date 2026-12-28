-- Tenant isolation for ERP catalog records.
USE school_erp;

ALTER TABLE erp_catalog_records ADD COLUMN school_id VARCHAR(64) NULL AFTER resource_type;

UPDATE erp_catalog_records
SET school_id = JSON_UNQUOTE(JSON_EXTRACT(data_json, '$.schoolId'))
WHERE school_id IS NULL
  AND JSON_EXTRACT(data_json, '$.schoolId') IS NOT NULL;

UPDATE erp_catalog_records SET school_id = 'sch-1' WHERE school_id IS NULL OR school_id = '';

ALTER TABLE erp_catalog_records MODIFY school_id VARCHAR(64) NOT NULL DEFAULT 'sch-1';
CREATE INDEX idx_catalog_school_resource ON erp_catalog_records (school_id, resource_type);
