-- Remove seeded demo/mock business data. Keeps demo login accounts (users, roles, memberships).
USE school_erp;

-- Parent links and guardian profiles created by mock seeds.
DELETE sp FROM student_parents sp
  JOIN students s ON s.id = sp.student_id
  WHERE s.id LIKE 'std-tz-%' OR s.id IN ('std-a-001', 'std-b-001');

DELETE FROM parents
  WHERE user_id IN (SELECT id FROM users WHERE email LIKE '%@dello.test')
     OR user_id = 'demo-parent';

DELETE FROM students
  WHERE id LIKE 'std-tz-%' OR id IN ('std-a-001', 'std-b-001');

-- Catalog rows inserted by TZ / dev mock seeds.
DELETE FROM erp_catalog_records
  WHERE resource_type IN (
    'dormitories', 'routes', 'vehicles', 'parents',
    'parent-portal-messages', 'school-events', 'transport-trips'
  );

-- Fee structures and class levels from mock seeds.
DELETE FROM fee_structures WHERE school_id = 'sch-1';
DELETE FROM school_class_levels WHERE school_id = 'sch-1';

-- Academic year fixture if present.
DELETE FROM academic_records WHERE school_id = 'sch-1';
