-- White-label multi-school platform: branding, domains, themes, deployments
USE school_erp;

CREATE TABLE IF NOT EXISTS school_branding (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  school_name VARCHAR(191) NOT NULL,
  short_name VARCHAR(64) NOT NULL DEFAULT '',
  logo_url VARCHAR(512) NOT NULL DEFAULT '',
  favicon_url VARCHAR(512) NOT NULL DEFAULT '',
  primary_color VARCHAR(16) NOT NULL DEFAULT '#2563EB',
  secondary_color VARCHAR(16) NOT NULL DEFAULT '#1E40AF',
  app_name VARCHAR(128) NOT NULL DEFAULT '',
  app_short_name VARCHAR(64) NOT NULL DEFAULT '',
  domain VARCHAR(255) NOT NULL DEFAULT '',
  email_from_name VARCHAR(128) NOT NULL DEFAULT '',
  email_address VARCHAR(191) NOT NULL DEFAULT '',
  sms_sender_id VARCHAR(32) NOT NULL DEFAULT '',
  support_phone VARCHAR(64) NOT NULL DEFAULT '',
  support_email VARCHAR(191) NOT NULL DEFAULT '',
  privacy_policy_url VARCHAR(512) NOT NULL DEFAULT '',
  terms_url VARCHAR(512) NOT NULL DEFAULT '',
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY uq_school_branding_school (school_id),
  CONSTRAINT fk_school_branding_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS school_themes (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  splash_image_url VARCHAR(512) NOT NULL DEFAULT '',
  android_app_name VARCHAR(128) NOT NULL DEFAULT '',
  ios_app_name VARCHAR(128) NOT NULL DEFAULT '',
  android_package_id VARCHAR(191) NOT NULL DEFAULT '',
  ios_bundle_id VARCHAR(191) NOT NULL DEFAULT '',
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY uq_school_theme_school (school_id),
  CONSTRAINT fk_school_theme_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS school_domains (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  hostname VARCHAR(255) NOT NULL,
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  verified TINYINT(1) NOT NULL DEFAULT 0,
  ssl_enabled TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY uq_school_domain_host (hostname),
  INDEX idx_school_domain_school (school_id),
  CONSTRAINT fk_school_domain_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS school_deployments (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  deployment_type ENUM(
    'SHARED',
    'DEDICATED_DATABASE',
    'DEDICATED_SERVER',
    'FULLY_DEDICATED'
  ) NOT NULL DEFAULT 'SHARED',
  server_name VARCHAR(128) NOT NULL DEFAULT '',
  server_ip VARCHAR(64) NOT NULL DEFAULT '',
  database_name VARCHAR(128) NOT NULL DEFAULT '',
  database_host VARCHAR(128) NOT NULL DEFAULT '',
  storage_provider VARCHAR(64) NOT NULL DEFAULT 'shared',
  active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY uq_school_deployment_school (school_id),
  CONSTRAINT fk_school_deployment_school FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE CASCADE
);
