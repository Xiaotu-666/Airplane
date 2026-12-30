-- Member A: team pre-review, department review, publication outbox and action history.
-- publications and appeals remain in workflow-d-schema.sql and share this workflow-owned database.
CREATE TABLE IF NOT EXISTS workflow_review (
    version_id VARCHAR(100) PRIMARY KEY,
    period_id VARCHAR(7) NOT NULL,
    scope_type VARCHAR(10) NOT NULL,
    scope_id VARCHAR(100) NOT NULL,
    business_version INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    version INT NOT NULL,
    round_no INT NOT NULL,
    submitted_by VARCHAR(100),
    final_reviewer_id VARCHAR(100),
    final_comment VARCHAR(2000),
    final_decided_at VARCHAR(40),
    created_at VARCHAR(40) NOT NULL,
    updated_at VARCHAR(40) NOT NULL
);

CREATE TABLE IF NOT EXISTS workflow_pre_review (
    version_id VARCHAR(100) NOT NULL,
    round_no INT NOT NULL,
    team_id VARCHAR(100) NOT NULL,
    reviewer_id VARCHAR(100) NOT NULL,
    decision VARCHAR(16) NOT NULL,
    comment VARCHAR(2000),
    decided_at VARCHAR(40) NOT NULL,
    trace_id VARCHAR(100) NOT NULL,
    PRIMARY KEY (version_id, round_no, team_id)
);

CREATE TABLE IF NOT EXISTS workflow_review_action (
    action_id VARCHAR(64) PRIMARY KEY,
    version_id VARCHAR(100) NOT NULL,
    round_no INT NOT NULL,
    step VARCHAR(20) NOT NULL,
    team_id VARCHAR(100),
    actor_id VARCHAR(100) NOT NULL,
    actor_role VARCHAR(40) NOT NULL,
    decision VARCHAR(20),
    comment VARCHAR(2000),
    before_status VARCHAR(20) NOT NULL,
    after_status VARCHAR(20) NOT NULL,
    before_version INT NOT NULL,
    after_version INT NOT NULL,
    occurred_at VARCHAR(40) NOT NULL,
    trace_id VARCHAR(100) NOT NULL,
    INDEX idx_review_action_version (version_id, occurred_at)
);

CREATE TABLE IF NOT EXISTS workflow_outbox (
    event_id VARCHAR(64) PRIMARY KEY,
    publication_id VARCHAR(100) NOT NULL,
    version_id VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL,
    revision INT NOT NULL,
    trace_id VARCHAR(100) NOT NULL,
    created_at VARCHAR(40) NOT NULL,
    sent_at VARCHAR(40),
    attempts INT NOT NULL DEFAULT 0,
    last_error VARCHAR(500),
    INDEX idx_outbox_pending (sent_at, created_at, event_id)
);

CREATE TABLE IF NOT EXISTS publication_effect (
    publication_id VARCHAR(100) PRIMARY KEY,
    start_ms BIGINT NOT NULL,
    sequence_no BIGINT NOT NULL,
    activated BOOLEAN NOT NULL DEFAULT FALSE,
    trace_id VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS publication_base (
    publication_id VARCHAR(100) NOT NULL,
    base_id VARCHAR(100) NOT NULL,
    PRIMARY KEY (publication_id,base_id)
);

CREATE TABLE IF NOT EXISTS official_publication (
    period_id VARCHAR(7) NOT NULL,
    base_id VARCHAR(100) NOT NULL,
    publication_id VARCHAR(100) NOT NULL,
    PRIMARY KEY (period_id,base_id),
    INDEX idx_official_publication_id (publication_id)
);

CREATE TABLE IF NOT EXISTS publication_guard_command (
    command_id VARCHAR(100) PRIMARY KEY,
    status VARCHAR(20) NOT NULL,
    deadline_ms BIGINT NOT NULL,
    trace_id VARCHAR(100) NOT NULL,
    personnel_guard VARCHAR(100),
    event_guard VARCHAR(100)
);
