-- Remove built-in demo schools and demo login accounts.
-- Keeps: schools not in the demo id list, and platform owner logins (superAdmin / admin demo).
USE school_erp;

-- Demo school tenants (re-seed only when SEED_DEMO_DATA=true).
DELETE FROM user_school_memberships
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE sp FROM student_parents sp
INNER JOIN students s ON s.id = sp.student_id
WHERE s.school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1')
   OR s.id LIKE 'std-lower-%'
   OR s.id LIKE 'std-rc-%'
   OR s.id LIKE 'std-tz-%';

DELETE wa FROM workflow_actions wa
INNER JOIN workflow_requests wr ON wr.id = wa.workflow_request_id
INNER JOIN students s ON s.id = wr.student_id
WHERE s.school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE wr FROM workflow_requests wr
INNER JOIN students s ON s.id = wr.student_id
WHERE s.school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE ar FROM attendance_records ar
INNER JOIN students s ON s.id = ar.student_id
WHERE s.school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE i FROM invoices i
INNER JOIN students s ON s.id = i.student_id
WHERE s.school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM students
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1')
   OR id LIKE 'std-lower-%'
   OR id LIKE 'std-rc-%'
   OR id LIKE 'std-tz-%';

DELETE FROM erp_catalog_records
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM academic_records
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM hr_employees
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM finance_accounts
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM staff_class_assignments
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM staff_subject_assignments
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM subject_teacher_records
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM user_schools
WHERE school_id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

DELETE FROM schools
WHERE id IN ('sch-chalinze-lower', 'sch-chalinze-secondary', 'sch-1');

-- Test staff created during setup (keep real school).
DELETE FROM user_school_memberships
WHERE user_id IN (
  SELECT id FROM (
    SELECT u.id FROM users u
    WHERE u.email LIKE 'teststaff%@demo.school.tz'
       OR u.email LIKE 'hmstaff%@demo.school.tz'
       OR u.email LIKE 't%@demo.school.tz' AND u.email NOT LIKE 'teacher%@demo.school.tz'
       OR u.email = 'x@y.z'
  ) t
);

DELETE FROM hr_employees WHERE user_id IN (
  SELECT id FROM (
    SELECT u.id FROM users u
    WHERE u.email LIKE 'teststaff%@demo.school.tz'
       OR u.email LIKE 'hmstaff%@demo.school.tz'
       OR u.email LIKE 't%@demo.school.tz' AND u.email NOT LIKE 'teacher%@demo.school.tz'
       OR u.email = 'x@y.z'
  ) t
);

DELETE ur FROM user_roles ur
INNER JOIN users u ON u.id = ur.user_id
WHERE u.id NOT IN ('demo-superAdmin', 'demo-admin', 'owner-001')
  AND (
    u.email LIKE '%@demo.school.tz'
    OR u.email LIKE '%@dello.test'
    OR u.email = 'x@y.z'
  );

DELETE FROM user_school_memberships
WHERE user_id IN (
  SELECT id FROM (
    SELECT u.id FROM users u
    WHERE u.id NOT IN ('demo-superAdmin', 'demo-admin', 'owner-001')
      AND (
        u.email LIKE '%@demo.school.tz'
        OR u.email LIKE '%@dello.test'
        OR u.email = 'x@y.z'
      )
  ) t
);

DELETE FROM refresh_tokens
WHERE user_id IN (
  SELECT id FROM (
    SELECT u.id FROM users u
    WHERE u.id NOT IN ('demo-superAdmin', 'demo-admin', 'owner-001')
      AND (
        u.email LIKE '%@demo.school.tz'
        OR u.email LIKE '%@dello.test'
        OR u.email = 'x@y.z'
      )
  ) t
);

DELETE FROM notifications
WHERE user_id IN (
  SELECT id FROM (
    SELECT u.id FROM users u
    WHERE u.id NOT IN ('demo-superAdmin', 'demo-admin', 'owner-001')
      AND (
        u.email LIKE '%@demo.school.tz'
        OR u.email LIKE '%@dello.test'
        OR u.email = 'x@y.z'
      )
  ) t
);

DELETE FROM parents
WHERE user_id IN (
  SELECT id FROM (
    SELECT u.id FROM users u
    WHERE u.id NOT IN ('demo-superAdmin', 'demo-admin', 'owner-001')
      AND (
        u.email LIKE '%@demo.school.tz'
        OR u.email LIKE '%@dello.test'
        OR u.email = 'x@y.z'
      )
  ) t
);

DELETE FROM users
WHERE id NOT IN ('demo-superAdmin', 'demo-admin', 'owner-001')
  AND (
    email LIKE '%@demo.school.tz'
    OR email LIKE '%@dello.test'
    OR email = 'x@y.z'
  );
