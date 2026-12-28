-- School staff accounts created before hrStaff existed in roles were left with no user_roles row.
USE school_erp;

INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), m.user_id, r.id, NOW()
FROM user_school_memberships m
INNER JOIN roles r ON r.code = 'hrStaff'
WHERE m.status = 'ACTIVE'
  AND NOT EXISTS (
    SELECT 1 FROM user_roles ur WHERE ur.user_id = m.user_id
  );
