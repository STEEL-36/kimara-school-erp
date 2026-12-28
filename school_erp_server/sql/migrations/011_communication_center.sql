-- Unified Communication & Approval Center (multi-school)
USE school_erp;

CREATE TABLE IF NOT EXISTS communication_items (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  category VARCHAR(32) NOT NULL,
  source_module VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  body TEXT,
  priority VARCHAR(16) NOT NULL DEFAULT 'MEDIUM',
  status VARCHAR(32) NOT NULL DEFAULT 'UNREAD',
  action_route VARCHAR(255) NULL,
  action_type VARCHAR(32) NULL,
  resource_id VARCHAR(64) NULL,
  resource_type VARCHAR(64) NULL,
  target_roles JSON NULL,
  target_user_id CHAR(36) NULL,
  metadata JSON NULL,
  created_at DATETIME NOT NULL,
  INDEX idx_comm_school (school_id),
  INDEX idx_comm_category (category)
);

CREATE TABLE IF NOT EXISTS communication_read_state (
  user_id CHAR(36) NOT NULL,
  item_id CHAR(36) NOT NULL,
  read_at DATETIME NOT NULL,
  acknowledged_at DATETIME NULL,
  PRIMARY KEY (user_id, item_id)
);

CREATE TABLE IF NOT EXISTS communication_center_audit (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  actor_user_id CHAR(36) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action VARCHAR(64) NOT NULL,
  detail TEXT,
  metadata JSON NULL,
  created_at DATETIME NOT NULL,
  INDEX idx_cc_audit_school (school_id)
);
