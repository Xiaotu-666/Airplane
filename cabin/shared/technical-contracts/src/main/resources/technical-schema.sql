CREATE TABLE IF NOT EXISTS operation_lock (
    lock_id INTEGER PRIMARY KEY
);
INSERT INTO operation_lock(lock_id) VALUES (1) ON DUPLICATE KEY UPDATE lock_id=lock_id;
CREATE TABLE IF NOT EXISTS command_dedup (
    command_key VARCHAR(64) PRIMARY KEY,
    payload_hash VARCHAR(64) NOT NULL,
    response_json LONGTEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS business_audit (
    audit_id VARCHAR(64) PRIMARY KEY,
    actor_id VARCHAR(100) NOT NULL,
    actor_role VARCHAR(40) NOT NULL,
    scope_type VARCHAR(20) NOT NULL,
    scope_id VARCHAR(100),
    object_type VARCHAR(40) NOT NULL,
    object_id VARCHAR(100) NOT NULL,
    action_name VARCHAR(50) NOT NULL,
    before_version INTEGER,
    after_version INTEGER,
    operated_at VARCHAR(40) NOT NULL,
    trace_id VARCHAR(100) NOT NULL,
    outcome VARCHAR(30) NOT NULL,
    team_id VARCHAR(100),
    employee_id VARCHAR(100)
);
