CREATE DATABASE IF NOT EXISTS school_erp;
USE school_erp;

CREATE TABLE IF NOT EXISTS users (
  id CHAR(36) PRIMARY KEY,
  email VARCHAR(191) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(191) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  must_change_password TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS roles (
  id CHAR(36) PRIMARY KEY,
  code VARCHAR(64) UNIQUE NOT NULL,
  name VARCHAR(128) NOT NULL
);

CREATE TABLE IF NOT EXISTS user_roles (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  role_id CHAR(36) NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_user_role (user_id, role_id),
  CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE IF NOT EXISTS students (
  id CHAR(36) PRIMARY KEY,
  admission_no VARCHAR(64) UNIQUE NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  student_type ENUM('BOARDING', 'DAY_SCHOLAR') NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  stream_name VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS workflow_requests (
  id CHAR(36) PRIMARY KEY,
  request_type ENUM('BOARDING', 'MEDICAL', 'DAY_SCHOLAR') NOT NULL,
  student_id CHAR(36) NOT NULL,
  requester_user_id CHAR(36) NOT NULL,
  current_stage VARCHAR(64) NOT NULL,
  status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  CONSTRAINT fk_workflow_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_workflow_requester FOREIGN KEY (requester_user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS workflow_actions (
  id CHAR(36) PRIMARY KEY,
  workflow_request_id CHAR(36) NOT NULL,
  actor_user_id CHAR(36) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action_type ENUM('REVIEW', 'ESCALATE', 'RECOMMEND', 'FINAL_APPROVE', 'REJECT') NOT NULL,
  notes TEXT,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_actions_workflow FOREIGN KEY (workflow_request_id) REFERENCES workflow_requests(id),
  CONSTRAINT fk_actions_actor FOREIGN KEY (actor_user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  token_hash VARCHAR(255) NOT NULL,
  expires_at DATETIME NOT NULL,
  revoked_at DATETIME NULL,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_refresh_user FOREIGN KEY (user_id) REFERENCES users(id),
  INDEX idx_refresh_user (user_id)
);

CREATE TABLE IF NOT EXISTS parents (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL UNIQUE,
  phone VARCHAR(32) NOT NULL,
  address VARCHAR(255) NULL,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_parent_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS student_parents (
  id CHAR(36) PRIMARY KEY,
  student_id CHAR(36) NOT NULL,
  parent_id CHAR(36) NOT NULL,
  relationship VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_student_parent (student_id, parent_id),
  CONSTRAINT fk_sp_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_sp_parent FOREIGN KEY (parent_id) REFERENCES parents(id)
);

CREATE TABLE IF NOT EXISTS attendance_records (
  id CHAR(36) PRIMARY KEY,
  student_id CHAR(36) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  school_date DATE NOT NULL,
  status ENUM('PRESENT', 'ABSENT', 'LATE', 'SICK') NOT NULL,
  source VARCHAR(32) NOT NULL DEFAULT 'DAILY',
  marked_by_user_id CHAR(36) NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_attendance_student_day (student_id, school_date),
  CONSTRAINT fk_att_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_att_marker FOREIGN KEY (marked_by_user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS invoices (
  id CHAR(36) PRIMARY KEY,
  student_id CHAR(36) NOT NULL,
  invoice_no VARCHAR(64) UNIQUE NOT NULL,
  amount_due DECIMAL(12, 2) NOT NULL,
  amount_paid DECIMAL(12, 2) NOT NULL DEFAULT 0,
  due_date DATE NOT NULL,
  status ENUM('PENDING', 'PARTIAL', 'PAID', 'OVERDUE') NOT NULL DEFAULT 'PENDING',
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_invoice_student FOREIGN KEY (student_id) REFERENCES students(id)
);

CREATE TABLE IF NOT EXISTS payments (
  id CHAR(36) PRIMARY KEY,
  invoice_id CHAR(36) NOT NULL,
  amount DECIMAL(12, 2) NOT NULL,
  method ENUM('CASH', 'BANK', 'MOBILE_MONEY', 'CARD') NOT NULL,
  reference_no VARCHAR(128) NULL,
  paid_at DATETIME NOT NULL,
  received_by_user_id CHAR(36) NOT NULL,
  CONSTRAINT fk_payment_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id),
  CONSTRAINT fk_payment_receiver FOREIGN KEY (received_by_user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS notifications (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  channel ENUM('PUSH', 'SMS', 'EMAIL', 'IN_APP') NOT NULL,
  title VARCHAR(191) NOT NULL,
  body TEXT NOT NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES users(id),
  INDEX idx_notification_user (user_id)
);

CREATE TABLE IF NOT EXISTS system_settings (
  setting_key VARCHAR(128) PRIMARY KEY,
  setting_value TEXT NOT NULL,
  updated_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS erp_catalog_records (
  id VARCHAR(64) PRIMARY KEY,
  resource_type VARCHAR(64) NOT NULL,
  data_json TEXT NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  INDEX idx_catalog_resource (resource_type)
);

CREATE TABLE IF NOT EXISTS audit_events (
  id CHAR(36) PRIMARY KEY,
  actor_user_id VARCHAR(64) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  resource_id VARCHAR(64) NULL,
  before_json TEXT NULL,
  after_json TEXT NULL,
  metadata_json TEXT NULL,
  created_at DATETIME NOT NULL,
  INDEX idx_audit_created_at (created_at),
  INDEX idx_audit_actor (actor_user_id),
  INDEX idx_audit_action (action),
  INDEX idx_audit_resource (resource_type)
);

CREATE TABLE IF NOT EXISTS login_attempts (
  lock_key VARCHAR(255) PRIMARY KEY,
  failure_count INT NOT NULL DEFAULT 0,
  first_failure_at DATETIME NULL,
  last_failure_at DATETIME NULL,
  lock_until DATETIME NULL,
  updated_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS escalation_events (
  id CHAR(36) PRIMARY KEY,
  workflow_request_id CHAR(36) NOT NULL,
  from_stage VARCHAR(64) NOT NULL,
  to_role VARCHAR(64) NOT NULL,
  reason VARCHAR(191) NOT NULL,
  metadata_json TEXT NULL,
  created_at DATETIME NOT NULL,
  INDEX idx_escalation_request (workflow_request_id),
  CONSTRAINT fk_escalation_request FOREIGN KEY (workflow_request_id) REFERENCES workflow_requests(id)
);
