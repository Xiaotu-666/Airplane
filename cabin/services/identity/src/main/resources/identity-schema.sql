CREATE TABLE IF NOT EXISTS users (
    user_id VARCHAR(100) PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    employee_id VARCHAR(100) NULL,
    role_code VARCHAR(40) NOT NULL,
    scope_type VARCHAR(20) NOT NULL,
    scope_id VARCHAR(100) NOT NULL,
    status VARCHAR(16) NOT NULL,
    version INT NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    created_at VARCHAR(40) NOT NULL,
    updated_at VARCHAR(40) NOT NULL,
    CONSTRAINT ux_identity_username UNIQUE (username)
);

CREATE TABLE IF NOT EXISTS identity_sessions (
    session_id VARCHAR(64) PRIMARY KEY,
    token_hash CHAR(64) NOT NULL,
    user_id VARCHAR(100) NOT NULL,
    created_at_ms BIGINT NOT NULL,
    expires_at_ms BIGINT NOT NULL,
    revoked_at_ms BIGINT NULL,
    CONSTRAINT ux_identity_token UNIQUE (token_hash),
    CONSTRAINT fk_identity_session_user FOREIGN KEY (user_id) REFERENCES users (user_id)
);

CREATE TABLE IF NOT EXISTS identity_idempotency (
    actor_id VARCHAR(100) NOT NULL,
    operation VARCHAR(100) NOT NULL,
    idem_key VARCHAR(200) NOT NULL,
    payload_hash CHAR(64) NOT NULL,
    response_json LONGTEXT NOT NULL,
    created_at VARCHAR(40) NOT NULL,
    PRIMARY KEY (actor_id, operation, idem_key)
);

CREATE TABLE IF NOT EXISTS identity_audit (
    audit_id VARCHAR(64) PRIMARY KEY,
    actor_id VARCHAR(100) NOT NULL,
    actor_role VARCHAR(40) NULL,
    object_type VARCHAR(30) NOT NULL,
    object_id VARCHAR(100) NOT NULL,
    action_name VARCHAR(40) NOT NULL,
    before_version INT NULL,
    after_version INT NULL,
    outcome VARCHAR(20) NOT NULL,
    trace_id VARCHAR(100) NOT NULL,
    occurred_at VARCHAR(40) NOT NULL,
    detail VARCHAR(500) NULL,
    INDEX idx_identity_audit_object (object_type, object_id, occurred_at)
);

CREATE TABLE IF NOT EXISTS identity_seed (
    seed_name VARCHAR(100) PRIMARY KEY,
    file_hash VARCHAR(64) NOT NULL,
    loaded_at VARCHAR(40) NOT NULL
);
