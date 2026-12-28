-- Persist full student admission profile for detail views and pending assignments.
USE school_erp;

ALTER TABLE students ADD COLUMN registration_json JSON NULL;
