-- Automation & rules engine (multi-school)
CREATE TABLE IF NOT EXISTS automation_rules (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT NULL,
  trigger_type VARCHAR(64) NOT NULL,
  schedule_type VARCHAR(32) NOT NULL DEFAULT 'REALTIME',
  conditions_json JSON NOT NULL,
  actions_json JSON NOT NULL,
  enabled TINYINT(1) NOT NULL DEFAULT 1,
  priority INT NOT NULL DEFAULT 100,
  module_scope VARCHAR(64) NOT NULL DEFAULT 'all',
  created_by_user_id VARCHAR(64) NOT NULL,
  created_by_role VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL,
  updated_by_user_id VARCHAR(64) NULL,
  updated_by_role VARCHAR(64) NULL,
  last_executed_at DATETIME NULL,
  execution_count INT NOT NULL DEFAULT 0,
  failure_count INT NOT NULL DEFAULT 0,
  INDEX idx_auto_rules_school (school_id),
  INDEX idx_auto_rules_trigger (school_id, trigger_type, enabled)
);

CREATE TABLE IF NOT EXISTS automation_execution_logs (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  rule_id VARCHAR(64) NOT NULL,
  rule_name VARCHAR(255) NOT NULL,
  trigger_type VARCHAR(64) NOT NULL,
  schedule_type VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  executed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  execution_result_json JSON NULL,
  failure_reason TEXT NULL,
  context_json JSON NULL,
  action_results_json JSON NULL,
  duration_ms INT NOT NULL DEFAULT 0,
  INDEX idx_auto_exec_school (school_id, executed_at),
  INDEX idx_auto_exec_rule (rule_id)
);

CREATE TABLE IF NOT EXISTS automation_audit (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  actor_user_id VARCHAR(64) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action VARCHAR(64) NOT NULL,
  detail VARCHAR(512) NOT NULL,
  metadata_json JSON NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_auto_audit_school (school_id, created_at)
);
