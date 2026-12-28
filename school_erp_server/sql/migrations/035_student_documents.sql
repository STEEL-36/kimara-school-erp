-- Student admission documents (passport photo, certificates, parent IDs).
CREATE TABLE IF NOT EXISTS student_documents (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  document_type VARCHAR(64) NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  mime_type VARCHAR(128) NULL,
  file_url VARCHAR(512) NULL,
  file_content MEDIUMTEXT NULL,
  version INT NOT NULL DEFAULT 1,
  uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_student_documents_student (student_id),
  INDEX idx_student_documents_school_type (school_id, document_type)
);
