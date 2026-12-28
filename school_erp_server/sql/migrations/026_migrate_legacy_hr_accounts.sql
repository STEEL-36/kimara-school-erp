-- Legacy HR logins were provisioned as accountsStaff; move them to hrStaff.
-- Finance staff (finance department or explicit finance module access) keep accountsStaff.
USE school_erp;

INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), u.id, r_hr.id, NOW()
FROM users u
INNER JOIN user_roles ur ON ur.user_id = u.id
INNER JOIN roles r_ac ON r_ac.id = ur.role_id AND r_ac.code = 'accountsStaff'
INNER JOIN roles r_hr ON r_hr.code = 'hrStaff'
WHERE NOT EXISTS (
  SELECT 1
  FROM user_roles ur_hr
  INNER JOIN roles r2 ON r2.id = ur_hr.role_id
  WHERE ur_hr.user_id = u.id AND r2.code = 'hrStaff'
)
AND NOT EXISTS (
  SELECT 1
  FROM user_roles ur_admin
  INNER JOIN roles r_admin ON r_admin.id = ur_admin.role_id
  WHERE ur_admin.user_id = u.id
    AND r_admin.code IN ('administration', 'superAdmin', 'headmaster')
)
AND NOT EXISTS (
  SELECT 1
  FROM hr_employees e
  LEFT JOIN hr_departments d ON d.id = e.department_id
  WHERE e.user_id = u.id
    AND (
      e.department_id = 'dept-fin'
      OR UPPER(COALESCE(d.code, '')) IN ('FIN', 'FINANCE', 'ACC', 'ACCOUNTS')
      OR LOWER(COALESCE(d.name, '')) LIKE '%finance%'
      OR LOWER(COALESCE(d.name, '')) LIKE '%account%'
      OR JSON_CONTAINS(COALESCE(e.profile_json, JSON_OBJECT()), '"finance"', '$.extraModuleAccess')
    )
);

DELETE ur
FROM user_roles ur
INNER JOIN roles r ON ur.role_id = r.id AND r.code = 'accountsStaff'
INNER JOIN users u ON u.id = ur.user_id
INNER JOIN (
  SELECT DISTINCT ur_hr.user_id
  FROM user_roles ur_hr
  INNER JOIN roles r_hr ON r_hr.id = ur_hr.role_id AND r_hr.code = 'hrStaff'
) upgraded ON upgraded.user_id = u.id
LEFT JOIN hr_employees e ON e.user_id = u.id
LEFT JOIN hr_departments d ON d.id = e.department_id
WHERE (
  e.user_id IS NULL
  OR (
    e.department_id <> 'dept-fin'
    AND UPPER(COALESCE(d.code, '')) NOT IN ('FIN', 'FINANCE', 'ACC', 'ACCOUNTS')
    AND LOWER(COALESCE(d.name, '')) NOT LIKE '%finance%'
    AND LOWER(COALESCE(d.name, '')) NOT LIKE '%account%'
    AND NOT JSON_CONTAINS(COALESCE(e.profile_json, JSON_OBJECT()), '"finance"', '$.extraModuleAccess')
  )
);

UPDATE hr_employees e
LEFT JOIN hr_departments d ON d.id = e.department_id
SET
  e.role_id = 'hrStaff',
  e.profile_json = CASE
    WHEN e.profile_json IS NULL THEN JSON_OBJECT('systemRole', 'hrStaff')
    ELSE JSON_SET(e.profile_json, '$.systemRole', 'hrStaff')
  END
WHERE e.role_id = 'accountsStaff'
  AND e.department_id <> 'dept-fin'
  AND UPPER(COALESCE(d.code, '')) NOT IN ('FIN', 'FINANCE', 'ACC', 'ACCOUNTS')
  AND LOWER(COALESCE(d.name, '')) NOT LIKE '%finance%'
  AND LOWER(COALESCE(d.name, '')) NOT LIKE '%account%'
  AND NOT JSON_CONTAINS(COALESCE(e.profile_json, JSON_OBJECT()), '"finance"', '$.extraModuleAccess');
