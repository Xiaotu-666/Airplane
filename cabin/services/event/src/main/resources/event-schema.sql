CREATE TABLE IF NOT EXISTS rules (
 rule_id VARCHAR(100) NOT NULL,
 rule_version VARCHAR(100) NOT NULL,
 category VARCHAR(32) NOT NULL,
 rule_name VARCHAR(255) NOT NULL,
 points DECIMAL(10,2) NOT NULL,
 effective_from VARCHAR(10) NOT NULL,
 effective_to VARCHAR(10) NOT NULL,
 PRIMARY KEY(rule_id,rule_version)
);
CREATE TABLE IF NOT EXISTS events (
 event_id VARCHAR(100) PRIMARY KEY,
 source_no VARCHAR(100) NOT NULL UNIQUE,
 current_revision VARCHAR(100) NOT NULL,
 active_revision VARCHAR(100),
 version INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS event_revisions (
 revision_id VARCHAR(100) PRIMARY KEY,
 event_id VARCHAR(100) NOT NULL,
 employee_id VARCHAR(100) NOT NULL,
 base_id VARCHAR(100) NOT NULL,
 team_id VARCHAR(100) NOT NULL,
 period_id VARCHAR(7) NOT NULL,
 rule_id VARCHAR(100) NOT NULL,
 rule_version VARCHAR(100) NOT NULL,
 points_snapshot DECIMAL(10,2) NOT NULL,
 record_json LONGTEXT NOT NULL,
 status VARCHAR(20) NOT NULL,
 version INTEGER NOT NULL,
 created_by VARCHAR(100) NOT NULL,
 submitted_by VARCHAR(100),
 appeal_id VARCHAR(100),
 reason VARCHAR(2000),
 replaces_revision VARCHAR(100),
 created_at VARCHAR(40) NOT NULL,
 reviewed_at VARCHAR(40),
 reviewer_id VARCHAR(100),
 review_comment VARCHAR(2000),
 INDEX idx_revision_event(event_id),
 INDEX idx_revision_appeal(appeal_id),
 INDEX idx_revision_period(period_id,base_id,status)
);
CREATE TABLE IF NOT EXISTS event_reviews (
 review_id VARCHAR(100) PRIMARY KEY,
 event_id VARCHAR(100) NOT NULL,
 revision_id VARCHAR(100) NOT NULL,
 submitter_user_id VARCHAR(100) NOT NULL,
 reviewer_user_id VARCHAR(100) NOT NULL,
 decision VARCHAR(15) NOT NULL,
 comment VARCHAR(2000) NOT NULL,
 reviewed_at VARCHAR(40) NOT NULL
);
CREATE TABLE IF NOT EXISTS source_watermarks (
 period_id VARCHAR(7) NOT NULL,
 base_id VARCHAR(100) NOT NULL,
 watermark BIGINT NOT NULL,
 PRIMARY KEY(period_id,base_id)
);
CREATE TABLE IF NOT EXISTS full_attendance_exclusions (
 revision_id VARCHAR(100) NOT NULL,
 base_id VARCHAR(100) NOT NULL,
 PRIMARY KEY(revision_id,base_id)
);
CREATE TABLE IF NOT EXISTS source_guards (
 guard_id VARCHAR(100) PRIMARY KEY,
 command_id VARCHAR(100) NOT NULL UNIQUE,
 period_id VARCHAR(7) NOT NULL,
 waters_json LONGTEXT NOT NULL,
 state VARCHAR(20) NOT NULL,
 created_at VARCHAR(40) NOT NULL
);
CREATE TABLE IF NOT EXISTS event_snapshots (
 snapshot_id VARCHAR(100) PRIMARY KEY,
 task_id VARCHAR(100) NOT NULL UNIQUE,
 request_hash VARCHAR(64) NOT NULL,
 source_version VARCHAR(64) NOT NULL,
 watermarks_json LONGTEXT NOT NULL,
 content_hash VARCHAR(64) NOT NULL,
 item_count INTEGER NOT NULL,
 items_json LONGTEXT NOT NULL,
 created_at VARCHAR(40) NOT NULL
);
CREATE TABLE IF NOT EXISTS import_batches (
 batch_id VARCHAR(100) PRIMARY KEY,
 owner_id VARCHAR(100) NOT NULL,
 file_hash VARCHAR(64) NOT NULL,
 mode VARCHAR(20) NOT NULL,
 status VARCHAR(20) NOT NULL,
 report_json LONGTEXT NOT NULL,
 created_at VARCHAR(40) NOT NULL
);
CREATE TABLE IF NOT EXISTS event_exports (
 task_id VARCHAR(100) PRIMARY KEY,
 owner_id VARCHAR(100) NOT NULL,
 scope_type VARCHAR(20) NOT NULL,
 scope_id VARCHAR(100) NOT NULL,
 employees_json LONGTEXT NOT NULL,
 csv_text LONGTEXT NOT NULL,
 created_at VARCHAR(40) NOT NULL
);
CREATE TABLE IF NOT EXISTS event_seed (
 seed_name VARCHAR(100) PRIMARY KEY,
 file_hash VARCHAR(64) NOT NULL,
 loaded_at VARCHAR(40) NOT NULL
);
