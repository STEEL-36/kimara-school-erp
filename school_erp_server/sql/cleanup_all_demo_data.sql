-- Purge all demo / mock / seed accounts and tenants.
-- Keeps: platform owner (owner-001) and real operational schools/users.
USE school_erp;

SET @keep_user_ids = 'owner-001';

-- Demo / seed school tenants (not real onboarding).
SET @demo_schools = 'sch-1,sch-chalinze-lower,sch-chalinze-secondary';

-- ---------------------------------------------------------------------------
-- Identify disposable users (demo, test, seed)
-- ---------------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS _purge_users;
CREATE TEMPORARY TABLE _purge_users (id CHAR(36) PRIMARY KEY);

INSERT IGNORE INTO _purge_users (id)
SELECT id FROM users
WHERE id != 'owner-001'
  AND (
    id LIKE 'demo-%'
    OR email LIKE '%@demo.school.tz'
    OR email LIKE '%@dello.test'
    OR email LIKE 'apitest%@school.tz'
    OR email LIKE 'teststaff%@%'
    OR email LIKE 'hmstaff%@%'
    OR email = 'x@y.z'
    OR email LIKE 'headmaster%@dello.test'
    OR full_name LIKE 'Demo %'
    OR full_name = 'API Test'
  );

-- ---------------------------------------------------------------------------
-- Business data tied to demo schools
-- ---------------------------------------------------------------------------
DELETE sp FROM student_parents sp
INNER JOIN students s ON s.id = sp.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-lower-%'
   OR s.id LIKE 'std-rc-%'
   OR s.id LIKE 'std-tz-%'
   OR s.id IN ('std-a-001', 'std-b-001');

DELETE FROM fee_adjustments
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR student_id LIKE 'std-%';

DELETE p FROM payments p
INNER JOIN invoices i ON i.id = p.invoice_id
INNER JOIN students s ON s.id = i.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-%';

DELETE i FROM invoices i
INNER JOIN students s ON s.id = i.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-%';

DELETE ee FROM escalation_events ee
INNER JOIN workflow_requests wr ON wr.id = ee.workflow_request_id
INNER JOIN students s ON s.id = wr.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-%';

DELETE wa FROM workflow_actions wa
INNER JOIN workflow_requests wr ON wr.id = wa.workflow_request_id
INNER JOIN students s ON s.id = wr.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-%';

DELETE wr FROM workflow_requests wr
INNER JOIN students s ON s.id = wr.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-%';

DELETE ar FROM attendance_records ar
INNER JOIN students s ON s.id = ar.student_id
WHERE s.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR s.id LIKE 'std-%';

DELETE FROM students
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR id LIKE 'std-lower-%'
   OR id LIKE 'std-rc-%'
   OR id LIKE 'std-tz-%'
   OR id IN ('std-a-001', 'std-b-001');

DELETE FROM erp_catalog_records
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR resource_type IN (
     'dormitories', 'routes', 'vehicles', 'parents',
     'parent-portal-messages', 'school-events', 'transport-trips'
   );

DELETE FROM necta_results WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM necta_candidates WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM necta_exam_configs WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM library_loans WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM library_books WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM lms_submissions WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_quiz_attempts WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_quizzes WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_assignments WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_materials WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_virtual_sessions WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_forum_posts WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM lms_lesson_plans WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM admissions_applications WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM alumni_profiles WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM verifiable_documents WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM campus_wallet_txns WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM campus_wallets WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM store_requisitions WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM store_items WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM facility_tickets WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM finance_budgets WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM gl_journal_entries WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_assets WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM procurement_orders WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM guardian_pickups WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM parental_consents WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM ptm_slots WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM student_counseling_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM telemetry_gps_pings WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM telemetry_biometric_events WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM telemetry_smartcard_events WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM hr_staff_leave_requests WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM boarding_bed_allocations WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM boarding_rooms WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM boarding_hostels WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM boarding_ops_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM boarding_guardian_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM discipline_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM health_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM kitchen_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM printing_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM secretary_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM security_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM transport_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM executive_records WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM exam_timetable_entries WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM timetables WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM timetable_audit WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM timetable_config WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM timetable_subject_requirements WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM timetable_substitutions WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM classrooms WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM campuses WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM academic_records
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE fl FROM finance_journal_lines fl
INNER JOIN finance_journal_entries fe ON fe.id = fl.journal_entry_id
WHERE fe.school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM finance_journal_entries
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM finance_accounts
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM fee_structures
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM school_branding WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_deployments WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_domains WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_modules WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_role_visibility WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_structures WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_themes WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');
DELETE FROM school_workflow_stages WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM school_class_levels
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM staff_class_assignments
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM staff_subject_assignments
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM subject_teacher_records
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM user_schools
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM user_school_memberships
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

-- Keep this after demo school FK children:
-- DELETE FROM hr_employees / hr_departments belonging to demo schools
DELETE FROM hr_employees
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR user_id IN (SELECT id FROM _purge_users)
   OR email LIKE 'apitest%@school.tz'
   OR email LIKE '%@demo.school.tz'
   OR email LIKE '%@dello.test'
   OR id LIKE 'emp-demo-%'
   OR (first_name = 'API' AND last_name = 'Test');

DELETE FROM hr_departments
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

DELETE FROM schools
WHERE id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary');

-- ---------------------------------------------------------------------------
-- Rows owned by disposable users
-- ---------------------------------------------------------------------------
DELETE FROM push_device_tokens
WHERE user_id IN (SELECT id FROM _purge_users);

DELETE FROM security_audit_log
WHERE school_id IN ('sch-1', 'sch-chalinze-lower', 'sch-chalinze-secondary')
   OR user_id IN (SELECT id FROM _purge_users);

DELETE FROM parents
WHERE user_id IN (SELECT id FROM _purge_users)
   OR user_id = 'demo-parent';

DELETE FROM user_school_memberships
WHERE user_id IN (SELECT id FROM _purge_users);

DELETE FROM user_academic_unit_assignments
WHERE user_id IN (SELECT id FROM _purge_users);

DELETE FROM user_roles
WHERE user_id IN (SELECT id FROM _purge_users);

DELETE FROM refresh_tokens
WHERE user_id IN (SELECT id FROM _purge_users);

DELETE FROM notifications
WHERE user_id IN (SELECT id FROM _purge_users);

DELETE FROM audit_events
WHERE actor_user_id IN (SELECT id FROM _purge_users)
   OR actor_user_id LIKE 'demo-%';

DELETE FROM login_attempts
WHERE lock_key LIKE '%@demo.school.tz|%'
   OR lock_key LIKE '%@dello.test|%'
   OR lock_key LIKE 'apitest%@school.tz|%'
   OR lock_key LIKE 'admin@schoolerp.com|%';

DELETE FROM message_deliveries
WHERE recipient LIKE '%@demo.school.tz'
   OR recipient LIKE 'apitest%@school.tz'
   OR recipient = 'x@y.z';

DELETE FROM users
WHERE id IN (SELECT id FROM _purge_users);

DROP TEMPORARY TABLE IF EXISTS _purge_users;
