-- Dedicated indexed relational domain tables replacing untyped erp_catalog_records for operational modules

CREATE TABLE IF NOT EXISTS transport_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_transport_school_type (school_id, resource_type),
  INDEX idx_transport_subject (school_id, subject_id),
  INDEX idx_transport_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS kitchen_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_kitchen_school_type (school_id, resource_type),
  INDEX idx_kitchen_subject (school_id, subject_id),
  INDEX idx_kitchen_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS health_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_health_school_type (school_id, resource_type),
  INDEX idx_health_subject (school_id, subject_id),
  INDEX idx_health_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS discipline_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_discipline_school_type (school_id, resource_type),
  INDEX idx_discipline_subject (school_id, subject_id),
  INDEX idx_discipline_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS security_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_security_school_type (school_id, resource_type),
  INDEX idx_security_subject (school_id, subject_id),
  INDEX idx_security_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS boarding_guardian_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_guardian_school_type (school_id, resource_type),
  INDEX idx_guardian_subject (school_id, subject_id),
  INDEX idx_guardian_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS secretary_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_secretary_school_type (school_id, resource_type),
  INDEX idx_secretary_subject (school_id, subject_id),
  INDEX idx_secretary_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS printing_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_printing_school_type (school_id, resource_type),
  INDEX idx_printing_subject (school_id, subject_id),
  INDEX idx_printing_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS executive_records (
  id VARCHAR(128) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  subject_id VARCHAR(128) NULL,
  status VARCHAR(64) NULL,
  record_date VARCHAR(32) NULL,
  data_json JSON NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_executive_school_type (school_id, resource_type),
  INDEX idx_executive_subject (school_id, subject_id),
  INDEX idx_executive_status (school_id, status)
);
