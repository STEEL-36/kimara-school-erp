-- Feature flags for school structure configuration
USE school_erp;

CREATE TABLE IF NOT EXISTS school_structures (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL UNIQUE,
  structure_type ENUM(
    'PRE_PRIMARY',
    'PRIMARY',
    'SECONDARY_O_LEVEL',
    'A_LEVEL',
    'PRE_PRIMARY_PRIMARY',
    'PRIMARY_SECONDARY',
    'SECONDARY_A_LEVEL',
    'PRE_PRIMARY_TO_A_LEVEL'
  ) NOT NULL,
  boarding_enabled TINYINT(1) NOT NULL DEFAULT 0,
  transport_enabled TINYINT(1) NOT NULL DEFAULT 0,
  health_enabled TINYINT(1) NOT NULL DEFAULT 1,
  discipline_enabled TINYINT(1) NOT NULL DEFAULT 1,
  library_enabled TINYINT(1) NOT NULL DEFAULT 0,
  security_enabled TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  CONSTRAINT fk_school_structure_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);
