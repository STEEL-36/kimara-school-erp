-- Dedicated HR officer role (HR duties only — not finance/students/parents).
USE school_erp;

INSERT INTO roles (id, code, name)
VALUES (UUID(), 'hrStaff', 'HR officer')
ON DUPLICATE KEY UPDATE name = VALUES(name);
