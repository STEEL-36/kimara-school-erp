-- Run on existing databases: mysql -u user -p school_erp < sql/migrations/002_erp_catalog.sql
USE school_erp;

CREATE TABLE IF NOT EXISTS erp_catalog_records (
  id VARCHAR(64) PRIMARY KEY,
  resource_type VARCHAR(64) NOT NULL,
  data_json TEXT NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  INDEX idx_catalog_resource (resource_type)
);
