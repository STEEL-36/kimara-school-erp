-- Optional bootstrap: role codes only. Create users and schools via admin onboarding or migrations.
USE school_erp;

INSERT INTO roles (id, code, name)
VALUES
  (UUID(), 'superAdmin', 'Super Admin'),
  (UUID(), 'administration', 'Administration'),
  (UUID(), 'academicMaster', 'Academic Master'),
  (UUID(), 'teacher', 'Teacher'),
  (UUID(), 'parent', 'Parent')
ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO system_settings (setting_key, setting_value, updated_at)
VALUES
  ('workflow_sla_profiles', '{"BOARDING":72,"MEDICAL":24,"DAY_SCHOLAR":48}', NOW()),
  ('workflow_notification_channels', '{"IN_APP":true,"PUSH":true,"SMS":true,"EMAIL":false}', NOW()),
  ('workflow_stage_timeouts', '{"teacherReview":24,"classTeacherReview":24,"boardingGuardianReview":24,"healthReview":12,"administrationApproval":24,"securityClearance":8}', NOW()),
  ('workflow_escalation_matrix', '{"teacherReview":"classTeacher","classTeacherReview":"academicMaster","boardingGuardianReview":"administration","healthReview":"administration","administrationApproval":"superAdmin","securityClearance":"administration"}', NOW())
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value), updated_at = NOW();
