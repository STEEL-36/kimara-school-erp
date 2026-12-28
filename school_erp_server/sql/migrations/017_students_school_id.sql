-- Tenant column on students
USE school_erp;

ALTER TABLE students ADD COLUMN school_id CHAR(36) NOT NULL DEFAULT 'sch-1';
ALTER TABLE students ADD INDEX idx_students_school_admission (school_id, admission_no);
