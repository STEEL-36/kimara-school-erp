-- Enterprise completion schema: Public Admissions CRM, Alumni, Verifiable Documents,
-- LMS Virtual/Forum/Lesson Plans, PTM, Counseling/IEP, Campus Wallet POS, Store & Facilities,
-- Guardian Pickups, Parental Consents, Budgets, and Staff Self-Service Leave.

CREATE TABLE IF NOT EXISTS admissions_applications (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  tracking_code VARCHAR(32) NOT NULL,
  applicant_name VARCHAR(160) NOT NULL,
  gender VARCHAR(16) NOT NULL DEFAULT 'UNSPECIFIED',
  date_of_birth VARCHAR(32) NULL,
  class_applied VARCHAR(64) NOT NULL,
  guardian_name VARCHAR(160) NOT NULL,
  guardian_phone VARCHAR(48) NOT NULL,
  guardian_email VARCHAR(160) NULL,
  stage VARCHAR(32) NOT NULL DEFAULT 'APPLIED',
  interview_at VARCHAR(64) NULL,
  entrance_score DECIMAL(6,2) NULL,
  notes TEXT NULL,
  documents_json JSON NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_adm_track (tracking_code),
  INDEX idx_adm_school_stage (school_id, stage)
);

CREATE TABLE IF NOT EXISTS alumni_profiles (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NULL,
  full_name VARCHAR(160) NOT NULL,
  graduation_year VARCHAR(16) NOT NULL,
  cohort VARCHAR(64) NULL,
  email VARCHAR(160) NULL,
  phone VARCHAR(48) NULL,
  current_institution VARCHAR(200) NULL,
  occupation VARCHAR(160) NULL,
  notes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_alumni_school_year (school_id, graduation_year)
);

CREATE TABLE IF NOT EXISTS verifiable_documents (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  verify_code VARCHAR(48) NOT NULL,
  document_type VARCHAR(48) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  student_name VARCHAR(160) NOT NULL,
  academic_year VARCHAR(32) NOT NULL,
  title VARCHAR(200) NOT NULL,
  summary_json JSON NOT NULL,
  checksum VARCHAR(128) NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'VALID',
  issued_by VARCHAR(64) NOT NULL,
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_ver_code (verify_code),
  INDEX idx_ver_school_student (school_id, student_id)
);

CREATE TABLE IF NOT EXISTS lms_virtual_sessions (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  subject_name VARCHAR(96) NOT NULL,
  title VARCHAR(200) NOT NULL,
  provider VARCHAR(32) NOT NULL DEFAULT 'MEET',
  meeting_url VARCHAR(512) NOT NULL,
  scheduled_at VARCHAR(64) NOT NULL,
  host_name VARCHAR(120) NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'SCHEDULED',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_vs_school (school_id, class_name)
);

CREATE TABLE IF NOT EXISTS lms_forum_posts (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  subject_name VARCHAR(96) NOT NULL,
  title VARCHAR(200) NOT NULL,
  body TEXT NOT NULL,
  author_id VARCHAR(64) NOT NULL,
  author_name VARCHAR(120) NOT NULL,
  author_role VARCHAR(48) NOT NULL,
  parent_post_id VARCHAR(64) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_forum_school (school_id, class_name)
);

CREATE TABLE IF NOT EXISTS lms_lesson_plans (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  subject_name VARCHAR(96) NOT NULL,
  week_number INT NOT NULL DEFAULT 1,
  topic VARCHAR(200) NOT NULL,
  objectives TEXT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'PLANNED',
  teacher_id VARCHAR(64) NOT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_lms_lp_school (school_id, class_name)
);

CREATE TABLE IF NOT EXISTS ptm_slots (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  teacher_id VARCHAR(64) NOT NULL,
  teacher_name VARCHAR(160) NOT NULL,
  slot_date VARCHAR(32) NOT NULL,
  start_time VARCHAR(16) NOT NULL,
  end_time VARCHAR(16) NOT NULL,
  location_or_link VARCHAR(200) NOT NULL DEFAULT 'Room 101',
  status VARCHAR(24) NOT NULL DEFAULT 'OPEN',
  student_id VARCHAR(64) NULL,
  parent_id VARCHAR(64) NULL,
  notes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_ptm_school_date (school_id, slot_date)
);

CREATE TABLE IF NOT EXISTS student_counseling_records (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  student_name VARCHAR(160) NOT NULL,
  record_type VARCHAR(32) NOT NULL DEFAULT 'COUNSELING',
  confidential_notes TEXT NOT NULL,
  accommodations TEXT NULL,
  action_plan TEXT NULL,
  counselor_id VARCHAR(64) NOT NULL,
  follow_up_date VARCHAR(32) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_counsel_school_stu (school_id, student_id)
);

CREATE TABLE IF NOT EXISTS campus_wallets (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  student_name VARCHAR(160) NOT NULL,
  card_uid VARCHAR(64) NULL,
  balance_tzs DECIMAL(12,2) NOT NULL DEFAULT 0,
  daily_limit_tzs DECIMAL(12,2) NOT NULL DEFAULT 15000,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_wallet_stu (school_id, student_id),
  INDEX idx_wallet_card (school_id, card_uid)
);

CREATE TABLE IF NOT EXISTS campus_wallet_txns (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  wallet_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  txn_type VARCHAR(32) NOT NULL,
  amount_tzs DECIMAL(12,2) NOT NULL,
  description VARCHAR(255) NOT NULL,
  actor_id VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_wtxn_school_stu (school_id, student_id)
);

CREATE TABLE IF NOT EXISTS store_items (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  sku VARCHAR(48) NOT NULL,
  name VARCHAR(160) NOT NULL,
  category VARCHAR(64) NOT NULL DEFAULT 'Uniform',
  quantity INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 10,
  unit_price_tzs DECIMAL(12,2) NOT NULL DEFAULT 0,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_store_school_cat (school_id, category)
);

CREATE TABLE IF NOT EXISTS store_requisitions (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  item_id VARCHAR(64) NOT NULL,
  item_name VARCHAR(160) NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  department VARCHAR(64) NOT NULL,
  requested_by VARCHAR(64) NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'PENDING',
  approved_by VARCHAR(64) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_sreq_school_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS facility_tickets (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  category VARCHAR(48) NOT NULL DEFAULT 'MAINTENANCE',
  location VARCHAR(120) NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NULL,
  priority VARCHAR(24) NOT NULL DEFAULT 'NORMAL',
  status VARCHAR(24) NOT NULL DEFAULT 'OPEN',
  reported_by VARCHAR(64) NOT NULL,
  assigned_to VARCHAR(64) NULL,
  resolution_notes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_fticket_school_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS guardian_pickups (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  student_name VARCHAR(160) NOT NULL,
  guardian_name VARCHAR(160) NOT NULL,
  guardian_phone VARCHAR(48) NOT NULL,
  id_number VARCHAR(64) NOT NULL,
  pickup_otp VARCHAR(16) NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'PENDING',
  verified_by VARCHAR(64) NULL,
  verified_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_gpickup_school (school_id, status)
);

CREATE TABLE IF NOT EXISTS parental_consents (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  parent_id VARCHAR(64) NOT NULL,
  consent_type VARCHAR(48) NOT NULL,
  granted TINYINT(1) NOT NULL DEFAULT 1,
  notes VARCHAR(255) NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_consent_stu_type (school_id, student_id, consent_type)
);

CREATE TABLE IF NOT EXISTS finance_budgets (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  department VARCHAR(64) NOT NULL,
  account_code VARCHAR(32) NOT NULL,
  fiscal_year VARCHAR(16) NOT NULL,
  allocated_tzs DECIMAL(14,2) NOT NULL,
  notes VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_budget_dept_year (school_id, department, account_code, fiscal_year)
);

CREATE TABLE IF NOT EXISTS hr_staff_leave_requests (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  staff_name VARCHAR(160) NOT NULL,
  leave_type VARCHAR(32) NOT NULL DEFAULT 'ANNUAL',
  start_date VARCHAR(32) NOT NULL,
  end_date VARCHAR(32) NOT NULL,
  reason TEXT NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'PENDING',
  reviewed_by VARCHAR(64) NULL,
  decision_notes TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_hr_leave_school (school_id, status)
);
