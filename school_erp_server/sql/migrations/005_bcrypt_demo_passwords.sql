-- Upgrade legacy demo_hash passwords to bcrypt for password "demo".
-- Run after pulling security updates: mysql school_erp < sql/migrations/005_bcrypt_demo_passwords.sql
USE school_erp;

UPDATE users
SET password_hash = '$2a$10$g50o/3HMh6NC4wDrCzPtSOjs2kUgX6lz90bkKE2cTBBVTwi7Bdm8S',
    updated_at = NOW()
WHERE password_hash = 'demo_hash';
