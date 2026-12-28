-- Staff class/subject assignments (tenant-scoped teacher scoping)
USE school_erp;

CREATE TABLE IF NOT EXISTS staff_class_assignments (
  user_id VARCHAR(64) NOT NULL,
  school_id VARCHAR(64) NOT NULL,
  teacher_name VARCHAR(128) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  stream_name VARCHAR(64) NOT NULL,
  PRIMARY KEY (user_id, school_id),
  INDEX idx_sca_school (school_id)
);

CREATE TABLE IF NOT EXISTS staff_subject_assignments (
  id CHAR(36) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  school_id VARCHAR(64) NOT NULL,
  teacher_name VARCHAR(128) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  stream_name VARCHAR(64) NOT NULL,
  subject VARCHAR(128) NOT NULL,
  INDEX idx_ssa_user_school (user_id, school_id)
);

CREATE TABLE IF NOT EXISTS hr_performance_reviews (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  review_period VARCHAR(64) NOT NULL,
  overall_rating DECIMAL(4,2) NOT NULL,
  comments TEXT,
  reviewer_id CHAR(36) NOT NULL,
  status VARCHAR(32) NOT NULL,
  metrics_json JSON NULL,
  INDEX idx_hr_review_school (school_id)
);

CREATE TABLE IF NOT EXISTS hr_disciplinary_records (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  incident_date DATE NOT NULL,
  incident_type VARCHAR(64) NOT NULL,
  description TEXT,
  action_taken TEXT,
  status VARCHAR(32) NOT NULL,
  INDEX idx_hr_disc_school (school_id)
);

CREATE TABLE IF NOT EXISTS hr_promotion_transfers (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  from_role VARCHAR(128) NOT NULL,
  to_role VARCHAR(128) NOT NULL,
  effective_date DATE NOT NULL,
  status VARCHAR(32) NOT NULL,
  INDEX idx_hr_promo_school (school_id)
);

CREATE TABLE IF NOT EXISTS hr_training_records (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  training_name VARCHAR(255) NOT NULL,
  provider VARCHAR(128) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NULL,
  status VARCHAR(32) NOT NULL,
  INDEX idx_hr_train_school (school_id)
);

CREATE TABLE IF NOT EXISTS timetable_subject_requirements (
  id CHAR(36) PRIMARY KEY,
  timetable_id CHAR(36) NOT NULL,
  school_id CHAR(36) NOT NULL,
  class_id VARCHAR(64) NOT NULL,
  class_label VARCHAR(128) NOT NULL,
  stream_id VARCHAR(64) NULL,
  combination_code VARCHAR(16) NULL,
  subject_id VARCHAR(64) NOT NULL,
  subject_name VARCHAR(128) NOT NULL,
  teacher_id VARCHAR(64) NOT NULL,
  teacher_name VARCHAR(128) NOT NULL,
  weekly_periods INT NOT NULL,
  requires_lab TINYINT(1) NOT NULL DEFAULT 0,
  INDEX idx_tt_req_tt (timetable_id)
);

ALTER TABLE workflow_requests ADD COLUMN school_id VARCHAR(64) NULL;
ALTER TABLE workflow_requests ADD INDEX idx_wf_school (school_id);
