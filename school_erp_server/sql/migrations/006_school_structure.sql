-- Multi-school SaaS: school structure configuration (System Owner controlled)
USE school_erp;

CREATE TABLE IF NOT EXISTS schools (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(191) NOT NULL,
  registration_number VARCHAR(128) NOT NULL DEFAULT '',
  region VARCHAR(128) NOT NULL DEFAULT '',
  district VARCHAR(128) NOT NULL DEFAULT '',
  ward VARCHAR(128) NOT NULL DEFAULT '',
  phone VARCHAR(64) NOT NULL DEFAULT '',
  email VARCHAR(191) NOT NULL DEFAULT '',
  logo_file_name VARCHAR(255) NULL,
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
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL
);

CREATE TABLE IF NOT EXISTS school_class_levels (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  academic_band VARCHAR(64) NOT NULL,
  class_name VARCHAR(128) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_school_class_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE,
  INDEX idx_school_class_school (school_id)
);

CREATE TABLE IF NOT EXISTS school_modules (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  module_code VARCHAR(64) NOT NULL,
  module_name VARCHAR(128) NOT NULL,
  enabled TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY uq_school_module (school_id, module_code),
  CONSTRAINT fk_school_module_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS school_role_visibility (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  role_code VARCHAR(64) NOT NULL,
  role_name VARCHAR(128) NOT NULL,
  visible TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_school_role (school_id, role_code),
  CONSTRAINT fk_school_role_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS school_workflow_stages (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  workflow_type VARCHAR(64) NOT NULL,
  stage_order INT NOT NULL,
  stage_code VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_school_workflow_stage (school_id, workflow_type, stage_order),
  CONSTRAINT fk_school_workflow_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE,
  INDEX idx_school_workflow (school_id, workflow_type)
);

CREATE TABLE IF NOT EXISTS user_schools (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  school_id CHAR(36) NOT NULL,
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_user_school (user_id, school_id),
  CONSTRAINT fk_user_school_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_user_school_school FOREIGN KEY (school_id) REFERENCES schools(id)
);
