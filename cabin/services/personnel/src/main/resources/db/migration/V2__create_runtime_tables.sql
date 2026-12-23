-- 基地/月水位及公示保护共用同一行锁，所有有效来源变更经过该行。
CREATE TABLE scope_guard (
    base_id VARCHAR(64) NOT NULL,
    period_id VARCHAR(7) NOT NULL,
    source_version BIGINT NOT NULL DEFAULT 0,
    command_id VARCHAR(64) NULL,
    guard_token VARCHAR(64) NULL,
    guard_owner VARCHAR(64) NULL,
    acquired_at DATETIME(6) NULL,
    PRIMARY KEY (base_id, period_id),
    KEY idx_scope_guard_command (command_id),
    CONSTRAINT fk_scope_guard_base FOREIGN KEY (base_id) REFERENCES organizations (org_id),
    CONSTRAINT ck_scope_version CHECK (source_version >= 0),
    CONSTRAINT ck_scope_guard_owner CHECK (
        (command_id IS NULL AND guard_token IS NULL AND guard_owner IS NULL AND acquired_at IS NULL)
        OR (command_id IS NOT NULL AND guard_token IS NOT NULL AND guard_owner IS NOT NULL AND acquired_at IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE source_snapshot (
    snapshot_id VARCHAR(64) PRIMARY KEY,
    task_id VARCHAR(64) NOT NULL,
    period_id VARCHAR(7) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    operator_id VARCHAR(64) NOT NULL,
    source_version VARCHAR(128) NOT NULL,
    item_count INT NOT NULL,
    content_hash CHAR(64) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    KEY idx_snapshot_task (task_id),
    CONSTRAINT ck_snapshot_scope CHECK (scope_type IN ('BASE','ALL')),
    CONSTRAINT ck_snapshot_count CHECK (item_count >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- ALL 快照保存逐基地水位，供发布前核对。
CREATE TABLE snapshot_scope (
    snapshot_id VARCHAR(64) NOT NULL,
    base_id VARCHAR(64) NOT NULL,
    source_version BIGINT NOT NULL,
    PRIMARY KEY (snapshot_id, base_id),
    CONSTRAINT fk_snapshot_scope_snapshot FOREIGN KEY (snapshot_id) REFERENCES source_snapshot (snapshot_id),
    CONSTRAINT ck_snapshot_scope_version CHECK (source_version >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE snapshot_item (
    snapshot_id VARCHAR(64) NOT NULL,
    item_key VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    display_name VARCHAR(300) NOT NULL,
    base_id VARCHAR(64) NOT NULL,
    team_id VARCHAR(64) NOT NULL,
    qualification VARCHAR(16) NOT NULL,
    attendance_revision_id VARCHAR(64) NULL,
    duty_days INT NULL,
    absence_days INT NULL,
    flight_minutes INT NULL,
    flight_count INT NULL,
    PRIMARY KEY (snapshot_id, item_key),
    UNIQUE KEY uk_snapshot_employee (snapshot_id, employee_id),
    CONSTRAINT fk_snapshot_item_snapshot FOREIGN KEY (snapshot_id) REFERENCES source_snapshot (snapshot_id),
    CONSTRAINT fk_snapshot_item_revision FOREIGN KEY (attendance_revision_id) REFERENCES attendance_revision (revision_id),
    CONSTRAINT ck_snapshot_item_attendance CHECK (
        (attendance_revision_id IS NULL AND duty_days IS NULL AND absence_days IS NULL
            AND flight_minutes IS NULL AND flight_count IS NULL)
        OR (attendance_revision_id IS NOT NULL AND duty_days IS NOT NULL AND absence_days IS NOT NULL
            AND flight_minutes IS NOT NULL AND flight_count IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE import_batch (
    batch_id VARCHAR(64) PRIMARY KEY,
    resource_type VARCHAR(32) NOT NULL,
    mode VARCHAR(16) NOT NULL,
    file_name VARCHAR(300) NOT NULL,
    file_hash CHAR(64) NOT NULL,
    dedupe_scope VARCHAR(64) NOT NULL DEFAULT 'DEFAULT',
    status VARCHAR(16) NOT NULL,
    total_rows INT NOT NULL,
    accepted_rows INT NOT NULL DEFAULT 0,
    error_rows INT NOT NULL DEFAULT 0,
    operator_id VARCHAR(64) NULL,
    source_kind VARCHAR(16) NOT NULL DEFAULT 'ONLINE',
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at DATETIME(6) NULL,
    UNIQUE KEY uk_import_file (resource_type, mode, file_hash, dedupe_scope),
    CONSTRAINT ck_import_mode CHECK (mode IN ('PREVIEW','COMMIT')),
    CONSTRAINT ck_import_status CHECK (status IN ('PENDING','RUNNING','SUCCEEDED','FAILED')),
    CONSTRAINT ck_import_rows CHECK (total_rows BETWEEN 0 AND 10000 AND accepted_rows >= 0
        AND error_rows >= 0 AND accepted_rows + error_rows <= total_rows),
    CONSTRAINT ck_import_source CHECK (source_kind IN ('SEED','ONLINE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE import_error (
    batch_id VARCHAR(64) NOT NULL,
    line_no INT NOT NULL,
    field_name VARCHAR(64) NOT NULL,
    error_code VARCHAR(64) NOT NULL,
    message VARCHAR(1000) NOT NULL,
    PRIMARY KEY (batch_id, line_no, field_name, error_code),
    CONSTRAINT fk_import_error_batch FOREIGN KEY (batch_id) REFERENCES import_batch (batch_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE idempotency_record (
    subject_id VARCHAR(64) NOT NULL,
    operation VARCHAR(96) NOT NULL,
    idempotency_key VARCHAR(128) NOT NULL,
    request_hash CHAR(64) NOT NULL,
    status VARCHAR(16) NOT NULL,
    response_status INT NULL,
    resource_id VARCHAR(64) NULL,
    response_body JSON NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    expires_at DATETIME(6) NULL,
    PRIMARY KEY (subject_id, operation, idempotency_key),
    KEY idx_idempotency_expiry (status, expires_at),
    CONSTRAINT ck_idempotency_status CHECK (status IN ('IN_PROGRESS','SUCCEEDED','FAILED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE audit_log (
    audit_id VARCHAR(64) PRIMARY KEY,
    actor_id VARCHAR(64) NULL,
    actor_kind VARCHAR(16) NOT NULL,
    action VARCHAR(64) NOT NULL,
    resource_type VARCHAR(32) NOT NULL,
    resource_id VARCHAR(64) NOT NULL,
    base_id VARCHAR(64) NULL,
    team_id VARCHAR(64) NULL,
    before_data JSON NULL,
    after_data JSON NULL,
    trace_id VARCHAR(128) NOT NULL,
    occurred_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    KEY idx_audit_object (resource_type, resource_id, occurred_at),
    KEY idx_audit_scope (base_id, team_id, occurred_at),
    KEY idx_audit_trace (trace_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE export_task (
    task_id VARCHAR(64) PRIMARY KEY,
    operator_id VARCHAR(64) NOT NULL,
    resource_type VARCHAR(32) NOT NULL,
    query_filter JSON NOT NULL,
    status VARCHAR(16) NOT NULL,
    file_key VARCHAR(300) NULL,
    error_code VARCHAR(64) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    expires_at DATETIME(6) NULL,
    KEY idx_export_operator (operator_id, created_at),
    CONSTRAINT ck_export_status CHECK (status IN ('PENDING','RUNNING','SUCCEEDED','FAILED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;
