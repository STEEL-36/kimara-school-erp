-- Extended employee profile (contact, academic, payroll, medical, assets, etc.)

ALTER TABLE hr_employees
  ADD COLUMN profile_json JSON NULL,
  ADD COLUMN emergency_contact VARCHAR(255) NULL,
  ADD COLUMN profile_photo VARCHAR(512) NULL;
