-- Multi-tenant security: user-school memberships and security audit trail

CREATE TABLE IF NOT EXISTS user_school_memberships (
  user_id VARCHAR(64) NOT NULL,
  school_id VARCHAR(64) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, school_id),
  INDEX idx_usm_school (school_id),
  INDEX idx_usm_user_status (user_id, status)
);

CREATE TABLE IF NOT EXISTS security_audit_log (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  school_id VARCHAR(64) NULL,
  action VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  resource_id VARCHAR(64) NULL,
  actor_role VARCHAR(64) NULL,
  ip_address VARCHAR(64) NULL,
  detail TEXT NULL,
  metadata_json JSON NULL,
  success TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_sec_audit_school_time (school_id, created_at),
  INDEX idx_sec_audit_user_time (user_id, created_at),
  INDEX idx_sec_audit_action (action)
);

