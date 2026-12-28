-- Store uploaded HR document bytes (base64) for employee enrollment.
ALTER TABLE hr_staff_documents
  ADD COLUMN mime_type VARCHAR(128) NULL AFTER file_name,
  ADD COLUMN file_content MEDIUMTEXT NULL AFTER file_url;
