-- Enterprise ERP extension tables: Library, LMS, NECTA, Telemetry, Procurement, Assets & GL

CREATE TABLE IF NOT EXISTS library_books (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  isbn VARCHAR(32) NOT NULL,
  title VARCHAR(255) NOT NULL,
  author VARCHAR(160) NOT NULL,
  category VARCHAR(64) NOT NULL DEFAULT 'General',
  total_copies INT NOT NULL DEFAULT 1,
  available_copies INT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lib_books_school (school_id, category)
);

CREATE TABLE IF NOT EXISTS library_loans (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  book_id VARCHAR(64) NOT NULL,
  borrower_id VARCHAR(64) NOT NULL,
  borrower_role VARCHAR(32) NOT NULL DEFAULT 'student',
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_at DATETIME NOT NULL,
  returned_at DATETIME NULL,
  fine_tzs DECIMAL(12,2) NOT NULL DEFAULT 0,
  status VARCHAR(24) NOT NULL DEFAULT 'ISSUED',
  INDEX idx_lib_loans_school_status (school_id, status),
  INDEX idx_lib_loans_borrower (school_id, borrower_id)
);

CREATE TABLE IF NOT EXISTS lms_materials (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  subject_name VARCHAR(96) NOT NULL,
  title VARCHAR(255) NOT NULL,
  content_url VARCHAR(512) NULL,
  summary TEXT NULL,
  created_by VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_mat_school_class (school_id, class_name)
);

CREATE TABLE IF NOT EXISTS lms_assignments (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  subject_name VARCHAR(96) NOT NULL,
  title VARCHAR(255) NOT NULL,
  instructions TEXT NULL,
  due_date VARCHAR(32) NOT NULL,
  max_score DECIMAL(6,2) NOT NULL DEFAULT 100,
  created_by VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_assign_school_class (school_id, class_name)
);

CREATE TABLE IF NOT EXISTS lms_submissions (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  assignment_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  answer_text TEXT NULL,
  attachment_url VARCHAR(512) NULL,
  score DECIMAL(6,2) NULL,
  feedback TEXT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'SUBMITTED',
  submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_sub_assign (school_id, assignment_id)
);

CREATE TABLE IF NOT EXISTS lms_quizzes (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  class_name VARCHAR(64) NOT NULL,
  subject_name VARCHAR(96) NOT NULL,
  title VARCHAR(255) NOT NULL,
  questions_json JSON NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_quiz_school (school_id, class_name)
);

CREATE TABLE IF NOT EXISTS lms_quiz_attempts (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  quiz_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  score DECIMAL(6,2) NOT NULL,
  total_questions INT NOT NULL,
  submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_lms_attempt_quiz (school_id, quiz_id)
);

CREATE TABLE IF NOT EXISTS necta_candidates (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  exam_level VARCHAR(16) NOT NULL,
  center_number VARCHAR(32) NOT NULL,
  candidate_number VARCHAR(32) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  full_name VARCHAR(160) NOT NULL,
  gender VARCHAR(8) NOT NULL,
  subjects_json JSON NOT NULL,
  academic_year VARCHAR(16) NOT NULL,
  UNIQUE KEY uq_necta_cand (school_id, exam_level, candidate_number),
  INDEX idx_necta_school_year (school_id, academic_year)
);

CREATE TABLE IF NOT EXISTS necta_results (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  exam_level VARCHAR(16) NOT NULL,
  candidate_number VARCHAR(32) NOT NULL,
  division VARCHAR(16) NOT NULL,
  points INT NOT NULL DEFAULT 0,
  grades_json JSON NOT NULL,
  academic_year VARCHAR(16) NOT NULL,
  imported_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_necta_res_school (school_id, exam_level, academic_year)
);

CREATE TABLE IF NOT EXISTS telemetry_biometric_events (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  device_id VARCHAR(64) NOT NULL,
  person_id VARCHAR(64) NOT NULL,
  person_type VARCHAR(24) NOT NULL,
  direction VARCHAR(16) NOT NULL,
  recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_bio_school_time (school_id, recorded_at)
);

CREATE TABLE IF NOT EXISTS telemetry_smartcard_events (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  card_uid VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  terminal_type VARCHAR(24) NOT NULL,
  amount_tzs DECIMAL(12,2) NOT NULL DEFAULT 0,
  status VARCHAR(24) NOT NULL DEFAULT 'APPROVED',
  recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_smartcard_school_time (school_id, recorded_at)
);

CREATE TABLE IF NOT EXISTS telemetry_gps_pings (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  vehicle_id VARCHAR(64) NOT NULL,
  route_id VARCHAR(64) NULL,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  speed_kmh DECIMAL(6,2) NOT NULL DEFAULT 0,
  recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_gps_school_vehicle (school_id, vehicle_id, recorded_at)
);

CREATE TABLE IF NOT EXISTS procurement_orders (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  vendor_name VARCHAR(160) NOT NULL,
  department VARCHAR(64) NOT NULL,
  items_json JSON NOT NULL,
  total_tzs DECIMAL(14,2) NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'DRAFT',
  created_by VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_po_school_status (school_id, status)
);

CREATE TABLE IF NOT EXISTS school_assets (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  asset_tag VARCHAR(64) NOT NULL,
  name VARCHAR(160) NOT NULL,
  category VARCHAR(64) NOT NULL,
  purchase_cost_tzs DECIMAL(14,2) NOT NULL DEFAULT 0,
  depreciation_rate_pct DECIMAL(5,2) NOT NULL DEFAULT 10,
  status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
  acquired_at VARCHAR(32) NULL,
  INDEX idx_assets_school (school_id, category)
);

CREATE TABLE IF NOT EXISTS gl_journal_entries (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  reference VARCHAR(64) NOT NULL,
  description VARCHAR(255) NOT NULL,
  lines_json JSON NOT NULL,
  total_debit DECIMAL(14,2) NOT NULL,
  total_credit DECIMAL(14,2) NOT NULL,
  posted_by VARCHAR(64) NOT NULL,
  posted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_gl_school_date (school_id, posted_at)
);
