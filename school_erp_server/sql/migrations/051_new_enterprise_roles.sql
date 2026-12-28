-- Register Librarian, Storekeeper, and Student roles in the roles lookup table.
USE school_erp;

INSERT INTO roles (id, code, name)
VALUES
  (UUID(), 'librarian', 'Librarian'),
  (UUID(), 'storekeeper', 'Storekeeper / Inventory'),
  (UUID(), 'student', 'Student')
ON DUPLICATE KEY UPDATE name = VALUES(name);
