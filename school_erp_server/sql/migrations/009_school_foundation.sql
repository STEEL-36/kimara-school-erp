-- Multi-school foundation: School entity fields + structure academic level flags
USE school_erp;

ALTER TABLE schools ADD COLUMN code VARCHAR(64) NOT NULL DEFAULT '';
ALTER TABLE schools ADD COLUMN short_name VARCHAR(128) NOT NULL DEFAULT '';
ALTER TABLE schools ADD COLUMN address VARCHAR(512) NOT NULL DEFAULT '';
ALTER TABLE schools ADD COLUMN status VARCHAR(32) NOT NULL DEFAULT 'ACTIVE';

ALTER TABLE school_structures ADD COLUMN pre_primary_enabled TINYINT(1) NOT NULL DEFAULT 0;
ALTER TABLE school_structures ADD COLUMN primary_enabled TINYINT(1) NOT NULL DEFAULT 0;
ALTER TABLE school_structures ADD COLUMN secondary_enabled TINYINT(1) NOT NULL DEFAULT 0;
ALTER TABLE school_structures ADD COLUMN a_level_enabled TINYINT(1) NOT NULL DEFAULT 0;
