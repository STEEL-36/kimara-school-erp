-- Push device tokens for server-side FCM notifications
CREATE TABLE IF NOT EXISTS push_device_tokens (
  school_id VARCHAR(64) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  device_token VARCHAR(512) NOT NULL,
  platform VARCHAR(32) NOT NULL DEFAULT 'unknown',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (school_id, user_id, device_token),
  INDEX idx_push_tokens_user (school_id, user_id)
);
