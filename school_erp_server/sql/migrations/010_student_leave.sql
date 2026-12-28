-- Student leave management (multi-school)
USE school_erp;

CREATE TABLE IF NOT EXISTS student_leave_requests (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  student_id CHAR(36) NOT NULL,
  parent_user_id CHAR(36) NOT NULL,
  leave_mode VARCHAR(32) NOT NULL,
  reason VARCHAR(64) NOT NULL,
  details TEXT,
  departure_date DATE NOT NULL,
  return_date DATE NOT NULL,
  actual_return_date DATETIME NULL,
  workflow_request_id VARCHAR(64) NOT NULL,
  workflow_type VARCHAR(64) NOT NULL,
  gate_pass_number VARCHAR(32) NULL,
  gate_pass_status VARCHAR(32) NOT NULL DEFAULT 'NONE',
  status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
  current_stage VARCHAR(64) NOT NULL,
  attendance_marked TINYINT(1) NOT NULL DEFAULT 0,
  attendance_status VARCHAR(32) NOT NULL DEFAULT 'APPROVED_LEAVE',
  approved_by CHAR(36) NULL,
  approved_at DATETIME NULL,
  exit_recorded_at DATETIME NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  INDEX idx_leave_school (school_id),
  INDEX idx_leave_student (student_id),
  INDEX idx_leave_parent (parent_user_id)
);

CREATE TABLE IF NOT EXISTS medical_leave_reviews (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  leave_request_id CHAR(36) NOT NULL,
  doctor_user_id CHAR(36) NOT NULL,
  findings TEXT,
  recommendation VARCHAR(32) NOT NULL,
  medical_report_url VARCHAR(512) NULL,
  escalate TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uq_medical_leave (leave_request_id)
);

CREATE TABLE IF NOT EXISTS student_leave_audit (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  leave_id CHAR(36) NOT NULL,
  action VARCHAR(64) NOT NULL,
  actor_id CHAR(36) NOT NULL,
  detail TEXT,
  created_at DATETIME NOT NULL,
  INDEX idx_leave_audit_school (school_id)
);
