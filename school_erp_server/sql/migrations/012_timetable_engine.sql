-- Timetable management & scheduling engine (multi-school)
USE school_erp;

CREATE TABLE IF NOT EXISTS timetable_config (
  school_id CHAR(36) PRIMARY KEY,
  school_days JSON NOT NULL,
  periods_per_day INT NOT NULL,
  period_duration_minutes INT NOT NULL,
  break_after_periods JSON NULL,
  lunch_after_period INT NULL,
  assembly_period INT NULL,
  include_saturday TINYINT(1) NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS classrooms (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  name VARCHAR(128) NOT NULL,
  type VARCHAR(32) NOT NULL,
  capacity INT NOT NULL,
  INDEX idx_classroom_school (school_id)
);

CREATE TABLE IF NOT EXISTS timetables (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  academic_year_id CHAR(36) NOT NULL,
  term_id CHAR(36) NOT NULL,
  name VARCHAR(255) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
  combination_code VARCHAR(16) NULL,
  class_id VARCHAR(64) NULL,
  stream_id VARCHAR(64) NULL,
  published_at DATETIME NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  INDEX idx_tt_school (school_id)
);

CREATE TABLE IF NOT EXISTS timetable_periods (
  id CHAR(36) PRIMARY KEY,
  timetable_id CHAR(36) NOT NULL,
  period_number INT NOT NULL,
  start_time VARCHAR(8) NOT NULL,
  end_time VARCHAR(8) NOT NULL,
  type VARCHAR(32) NOT NULL,
  INDEX idx_tt_period (timetable_id)
);

CREATE TABLE IF NOT EXISTS timetable_entries (
  id CHAR(36) PRIMARY KEY,
  timetable_id CHAR(36) NOT NULL,
  class_id VARCHAR(64) NOT NULL,
  class_label VARCHAR(128) NOT NULL,
  stream_id VARCHAR(64) NULL,
  combination_code VARCHAR(16) NULL,
  subject_id VARCHAR(64) NOT NULL,
  subject_name VARCHAR(128) NOT NULL,
  teacher_id VARCHAR(64) NOT NULL,
  teacher_name VARCHAR(128) NOT NULL,
  room_id VARCHAR(64) NOT NULL,
  room_name VARCHAR(128) NOT NULL,
  day_of_week VARCHAR(16) NOT NULL,
  period_id CHAR(36) NOT NULL,
  period_number INT NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  INDEX idx_tt_entry_tt (timetable_id),
  INDEX idx_tt_entry_teacher (teacher_id),
  INDEX idx_tt_entry_class (class_id)
);

CREATE TABLE IF NOT EXISTS teacher_availability (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  teacher_id VARCHAR(64) NOT NULL,
  day_of_week VARCHAR(16) NOT NULL,
  period_number INT NOT NULL,
  available TINYINT(1) NOT NULL,
  INDEX idx_avail_teacher (teacher_id)
);

CREATE TABLE IF NOT EXISTS timetable_substitutions (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  timetable_id CHAR(36) NOT NULL,
  entry_id CHAR(36) NOT NULL,
  original_teacher_id VARCHAR(64) NOT NULL,
  substitute_teacher_id VARCHAR(64) NOT NULL,
  substitute_date DATE NOT NULL,
  reason TEXT,
  status VARCHAR(32) NOT NULL,
  created_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS exam_timetable_entries (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  examination_id CHAR(36) NOT NULL,
  class_label VARCHAR(128) NOT NULL,
  combination_code VARCHAR(16) NULL,
  subject_name VARCHAR(128) NOT NULL,
  exam_date DATE NOT NULL,
  start_time VARCHAR(8) NOT NULL,
  end_time VARCHAR(8) NOT NULL,
  room_id VARCHAR(64) NOT NULL,
  supervisor_id VARCHAR(64) NOT NULL,
  INDEX idx_exam_tt_school (school_id)
);

CREATE TABLE IF NOT EXISTS timetable_audit (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  actor_user_id CHAR(36) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action VARCHAR(64) NOT NULL,
  detail TEXT,
  metadata JSON NULL,
  created_at DATETIME NOT NULL,
  INDEX idx_tt_audit_school (school_id)
);
