-- School-level admin (superAdmin + administration) + one school.
-- For PLATFORM System Owner only, use create-system-owner.example.sql instead.
-- 1) Generate hash:  cd school_erp_server && dart run tool/hash_demo_password.dart YourPassword
-- 2) Replace PASTE_BCRYPT_HASH_HERE below
-- 3) mysql -h 127.0.0.1 -P 3307 -u school_erp_user -pschool_erp_pass school_erp < sql/create-admin.example.sql

USE school_erp;

SET @user_id = 'admin-001';
SET @email = 'admin@your-school.tz';
SET @password_hash = 'PASTE_BCRYPT_HASH_HERE';
SET @full_name = 'System Administrator';
SET @school_id = 'sch-1';

-- Minimal school (required for login activeSchoolId)
INSERT INTO schools (
  id, code, name, short_name, registration_number, region, district, ward,
  phone, email, address, structure_type, status, is_active, created_at, updated_at
) VALUES (
  @school_id, 'MAIN', 'My School', 'My School', '', 'Dar es Salaam', 'Kinondoni', '',
  '', @email, '', 'PRE_PRIMARY_TO_A_LEVEL', 'ACTIVE', 1, NOW(), NOW()
) ON DUPLICATE KEY UPDATE name = VALUES(name), updated_at = NOW();

INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES (@user_id, @email, @password_hash, @full_name, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), updated_at = NOW();

INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), @user_id, r.id, NOW()
FROM roles r
WHERE r.code IN ('superAdmin', 'administration')
ON DUPLICATE KEY UPDATE user_id = user_id;

INSERT INTO user_school_memberships (user_id, school_id, status)
VALUES (@user_id, @school_id, 'ACTIVE')
ON DUPLICATE KEY UPDATE status = 'ACTIVE';
