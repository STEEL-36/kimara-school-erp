-- Roles for Head Matron / Patron staff assignment from HR.
USE school_erp;

INSERT INTO roles (id, code, name)
VALUES
  (UUID(), 'headBoarding', 'Head Matron / Patron'),
  (UUID(), 'boardingGuardian', 'Matron / Patron'),
  (UUID(), 'academicStaff', 'Academic Staff'),
  (UUID(), 'healthOfficer', 'Health Officer'),
  (UUID(), 'securityOfficer', 'Security Officer'),
  (UUID(), 'kitchenStaff', 'Kitchen Staff')
ON DUPLICATE KEY UPDATE name = VALUES(name);
