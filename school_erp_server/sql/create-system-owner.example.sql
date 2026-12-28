-- Platform System Owner (superAdmin) — prefer the terminal script:
--   ./scripts/create-system-owner.sh owner@dello.tz 'YourPassword'
--
-- Manual: hash with `dart run tool/hash_password.dart "YourPassword"`, paste below, then mysql < this file

USE school_erp;

SET @user_id = 'owner-001';
SET @email = 'owner@your-platform.tz';
SET @password_hash = 'PASTE_BCRYPT_HASH_HERE';
SET @full_name = 'Platform System Owner';

INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES (@user_id, @email, @password_hash, @full_name, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), updated_at = NOW();

-- System Owner = superAdmin only (not school administration)
INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), @user_id, r.id, NOW()
FROM roles r
WHERE r.code = 'superAdmin'
ON DUPLICATE KEY UPDATE user_id = user_id;

-- Optional: link to a school for default activeSchoolId on login.
-- You can skip this and create schools from System Owner → Schools in the app.
-- SET @school_id = 'sch-1';
-- INSERT INTO schools (...) ... same as create-admin.example.sql
-- INSERT INTO user_school_memberships (user_id, school_id, status) VALUES (@user_id, @school_id, 'ACTIVE');
