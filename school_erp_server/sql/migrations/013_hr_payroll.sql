-- Human Resource Management & Payroll (multi-school)
USE school_erp;

CREATE TABLE IF NOT EXISTS hr_departments (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  name VARCHAR(128) NOT NULL,
  code VARCHAR(32) NOT NULL,
  INDEX idx_hr_dept_school (school_id)
);

CREATE TABLE IF NOT EXISTS hr_employees (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_number VARCHAR(32) NOT NULL,
  first_name VARCHAR(128) NOT NULL,
  middle_name VARCHAR(128) NULL,
  last_name VARCHAR(128) NOT NULL,
  gender VARCHAR(16) NOT NULL,
  date_of_birth DATE NULL,
  phone VARCHAR(32) NULL,
  email VARCHAR(255) NULL,
  address TEXT NULL,
  national_id VARCHAR(64) NULL,
  tin_number VARCHAR(64) NULL,
  nssf_number VARCHAR(64) NULL,
  pension_number VARCHAR(64) NULL,
  department_id CHAR(36) NOT NULL,
  role_id VARCHAR(64) NOT NULL,
  employment_type VARCHAR(32) NOT NULL,
  hire_date DATE NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
  user_id CHAR(36) NULL,
  basic_salary DECIMAL(14,2) NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY uq_employee_number (school_id, employee_number),
  INDEX idx_hr_emp_school (school_id)
);

CREATE TABLE IF NOT EXISTS hr_staff_documents (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  document_type VARCHAR(64) NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  file_url VARCHAR(512) NOT NULL,
  version INT NOT NULL DEFAULT 1,
  uploaded_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS hr_staff_attendance (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  attendance_date DATE NOT NULL,
  check_in VARCHAR(8) NULL,
  check_out VARCHAR(8) NULL,
  status VARCHAR(32) NOT NULL,
  source VARCHAR(32) NULL,
  INDEX idx_hr_att_emp (employee_id)
);

CREATE TABLE IF NOT EXISTS hr_leave_requests (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  leave_type VARCHAR(32) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  days INT NOT NULL,
  reason TEXT,
  status VARCHAR(32) NOT NULL,
  current_stage VARCHAR(64) NOT NULL,
  workflow_request_id VARCHAR(64) NULL,
  approved_by CHAR(36) NULL,
  approved_at DATETIME NULL,
  created_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS hr_staff_loans (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  loan_type VARCHAR(32) NOT NULL,
  amount DECIMAL(14,2) NOT NULL,
  balance DECIMAL(14,2) NOT NULL,
  monthly_deduction DECIMAL(14,2) NOT NULL,
  start_date DATE NOT NULL,
  status VARCHAR(32) NOT NULL
);

CREATE TABLE IF NOT EXISTS hr_payroll_runs (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  period_label VARCHAR(128) NOT NULL,
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  status VARCHAR(32) NOT NULL,
  total_gross DECIMAL(14,2) NOT NULL,
  total_net DECIMAL(14,2) NOT NULL,
  employee_count INT NOT NULL,
  processed_at DATETIME NULL,
  created_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS hr_payslips (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  payroll_run_id CHAR(36) NOT NULL,
  employee_id CHAR(36) NOT NULL,
  earnings JSON NOT NULL,
  deductions JSON NOT NULL,
  gross_salary DECIMAL(14,2) NOT NULL,
  net_salary DECIMAL(14,2) NOT NULL,
  period_label VARCHAR(128) NOT NULL
);

CREATE TABLE IF NOT EXISTS hr_audit (
  id CHAR(36) PRIMARY KEY,
  school_id CHAR(36) NOT NULL,
  actor_user_id CHAR(36) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action VARCHAR(64) NOT NULL,
  detail TEXT,
  metadata JSON NULL,
  created_at DATETIME NOT NULL
);
