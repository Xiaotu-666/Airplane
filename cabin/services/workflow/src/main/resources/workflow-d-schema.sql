-- Shared workflow-owned publication table, to be maintained by the publication module.
CREATE TABLE IF NOT EXISTS publications (
 publication_id VARCHAR(100) PRIMARY KEY,
 period_id VARCHAR(7) NOT NULL,
 scope_type VARCHAR(10) NOT NULL,
 scope_id VARCHAR(100) NOT NULL,
 result_version INTEGER NOT NULL,
 version_id VARCHAR(100) NOT NULL,
 status VARCHAR(20) NOT NULL,
 start_at VARCHAR(40) NOT NULL,
 end_at VARCHAR(40) NOT NULL,
 approved_by VARCHAR(100) NOT NULL,
 version INTEGER NOT NULL,
 UNIQUE(period_id,scope_type,scope_id,version_id)
);
CREATE TABLE IF NOT EXISTS appeals (
 appeal_id VARCHAR(100) PRIMARY KEY,
 publication_id VARCHAR(100) NOT NULL,
 target_version_id VARCHAR(100) NOT NULL,
 employee_id VARCHAR(100) NOT NULL,
 base_id VARCHAR(100) NOT NULL,
 team_id VARCHAR(100) NOT NULL,
 submitted_at VARCHAR(40) NOT NULL,
 reason VARCHAR(2000) NOT NULL,
 status VARCHAR(30) NOT NULL,
 version INTEGER NOT NULL,
 active_key VARCHAR(64) UNIQUE,
 investigator_id VARCHAR(100),
 investigation VARCHAR(2000),
 investigated_at VARCHAR(40),
 reviewer_id VARCHAR(100),
 resolution VARCHAR(2000),
 decided_at VARCHAR(40),
 revision_id VARCHAR(100),
 correction_kind VARCHAR(20),
 trace_id VARCHAR(100),
 last_error VARCHAR(100),
 INDEX idx_appeal_pub(publication_id,status),
 INDEX idx_appeal_team(team_id,status)
);
CREATE TABLE IF NOT EXISTS appeal_commands (
 command_id VARCHAR(100) PRIMARY KEY,
 appeal_id VARCHAR(100) NOT NULL,
 period_id VARCHAR(7) NOT NULL,
 scope_type VARCHAR(10) NOT NULL,
 scope_id VARCHAR(100) NOT NULL,
 revision_id VARCHAR(100) NOT NULL,
 state VARCHAR(20) NOT NULL,
 attempt INTEGER NOT NULL,
 task_id VARCHAR(100),
 version_id VARCHAR(100),
 new_publication_id VARCHAR(100),
 last_error VARCHAR(100),
 UNIQUE(appeal_id,period_id,scope_type,scope_id)
);
CREATE TABLE IF NOT EXISTS workflow_d_seed (
 seed_name VARCHAR(100) PRIMARY KEY,
 file_hash VARCHAR(64) NOT NULL,
 loaded_at VARCHAR(40) NOT NULL
);
CREATE TABLE IF NOT EXISTS appeal_command_origin (
 command_id VARCHAR(100) PRIMARY KEY,
 version_id VARCHAR(100) NOT NULL
);
