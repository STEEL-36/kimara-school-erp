-- HR officers must not retain a parent role from legacy fallbacks.
USE school_erp;

DELETE ur
FROM user_roles ur
INNER JOIN roles r ON r.id = ur.role_id AND r.code = 'parent'
INNER JOIN (
  SELECT DISTINCT ur_hr.user_id
  FROM user_roles ur_hr
  INNER JOIN roles r_hr ON r_hr.id = ur_hr.role_id AND r_hr.code = 'hrStaff'
) hr_users ON hr_users.user_id = ur.user_id;
