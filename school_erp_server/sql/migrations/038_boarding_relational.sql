-- Relational boarding inventory (hostels, rooms, bed allocations)
CREATE TABLE IF NOT EXISTS boarding_hostels (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  name VARCHAR(128) NOT NULL,
  gender VARCHAR(16) NOT NULL DEFAULT 'MIXED',
  total_rooms INT NOT NULL DEFAULT 0,
  capacity INT NOT NULL DEFAULT 0,
  occupied_beds INT NOT NULL DEFAULT 0,
  blocks_json JSON NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_boarding_hostels_school (school_id)
);

CREATE TABLE IF NOT EXISTS boarding_rooms (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  hostel_id VARCHAR(64) NOT NULL,
  block VARCHAR(32) NOT NULL DEFAULT '',
  floor INT NOT NULL DEFAULT 0,
  room_number VARCHAR(32) NOT NULL,
  capacity INT NOT NULL DEFAULT 0,
  occupied INT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_boarding_rooms_hostel (hostel_id),
  INDEX idx_boarding_rooms_school (school_id)
);

CREATE TABLE IF NOT EXISTS boarding_bed_allocations (
  id VARCHAR(64) PRIMARY KEY,
  school_id VARCHAR(64) NOT NULL,
  student_id VARCHAR(64) NOT NULL,
  hostel_id VARCHAR(64) NOT NULL,
  room_id VARCHAR(64) NOT NULL,
  bed_label VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'OCCUPIED',
  allocated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_boarding_student_active (school_id, student_id, status),
  INDEX idx_boarding_alloc_student (student_id),
  INDEX idx_boarding_alloc_room (room_id)
);
