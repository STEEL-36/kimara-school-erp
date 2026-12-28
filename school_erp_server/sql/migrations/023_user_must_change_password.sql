-- Force password change after provisioning a school administrator with a temporary password.

ALTER TABLE users
  ADD COLUMN must_change_password TINYINT(1) NOT NULL DEFAULT 0;
