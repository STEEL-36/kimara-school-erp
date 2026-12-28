-- Roles required for Settings → Staff accounts → Assign employee profiles.
-- UI allows these codes; user_roles FK requires matching rows in roles.
USE school_erp;

INSERT INTO roles (id, code, name)
VALUES
  (UUID(), 'headmaster', 'Headmaster'),
  (UUID(), 'accountsStaff', 'Accounts / Finance'),
  (UUID(), 'classTeacher', 'Class Teacher'),
  (UUID(), 'subjectTeacher', 'Subject Teacher'),
  (UUID(), 'schoolSecretary', 'Secretary'),
  (UUID(), 'schoolDoctor', 'School Doctor'),
  (UUID(), 'schoolNurse', 'Nurse'),
  (UUID(), 'headDriver', 'Head Driver'),
  (UUID(), 'driver', 'Driver'),
  (UUID(), 'headSecurity', 'Head Security'),
  (UUID(), 'securityGuard', 'Security Guard'),
  (UUID(), 'headChef', 'Head Chef'),
  (UUID(), 'disciplineOfficer', 'Discipline Officer'),
  (UUID(), 'printingOfficer', 'Printing Officer'),
  (UUID(), 'schoolDirector', 'School Director')
ON DUPLICATE KEY UPDATE name = VALUES(name);
