-- Enhanced Tanzania NECTA module: Center registration configs, PReM/CA tracking on candidates,
-- and extended result metadata (candidate name, evaluation status).

CREATE TABLE IF NOT EXISTS necta_exam_configs (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  exam_level VARCHAR(16) NOT NULL,
  center_number VARCHAR(32) NOT NULL,
  center_name VARCHAR(200) NOT NULL,
  target_class VARCHAR(64) NOT NULL DEFAULT 'Form IV',
  academic_year VARCHAR(16) NOT NULL,
  status VARCHAR(24) NOT NULL DEFAULT 'OPEN',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_necta_cfg (school_id, exam_level, academic_year)
);

ALTER TABLE necta_candidates
  ADD COLUMN prem_number VARCHAR(48) NULL,
  ADD COLUMN ca_scores_json JSON NULL,
  ADD COLUMN status VARCHAR(24) NOT NULL DEFAULT 'REGISTERED';

ALTER TABLE necta_results
  ADD COLUMN full_name VARCHAR(160) NULL,
  ADD COLUMN status VARCHAR(24) NOT NULL DEFAULT 'PUBLISHED';
