CREATE TABLE periods (
    period_id VARCHAR(7) PRIMARY KEY,
    start_on DATE NOT NULL,
    end_on DATE NOT NULL,
    rule_set_version VARCHAR(64) NOT NULL,
    CONSTRAINT ck_period_dates CHECK (start_on < end_on)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- 幂等键先占位，任务与占位记录在同一事务中写入。终态任务也保留原键。
CREATE TABLE idempotency_record (
    subject_id VARCHAR(64) NOT NULL,
    operation VARCHAR(16) NOT NULL,
    idempotency_key VARCHAR(128) NOT NULL,
    request_hash CHAR(64) NOT NULL,
    task_id VARCHAR(64) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (subject_id, operation, idempotency_key),
    UNIQUE KEY uk_idempotency_task (task_id),
    CONSTRAINT ck_idempotency_operation CHECK (operation IN ('MONTHLY','AGGREGATE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE calc_task (
    task_id VARCHAR(64) PRIMARY KEY,
    operator_id VARCHAR(64) NOT NULL,
    operation VARCHAR(16) NOT NULL,
    period_key VARCHAR(12) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    request_json JSON NOT NULL,
    input_snapshot_id VARCHAR(64) NULL,
    trace_id VARCHAR(128) NOT NULL,
    status VARCHAR(16) NOT NULL,
    stage VARCHAR(32) NOT NULL,
    lease_owner VARCHAR(64) NULL,
    lease_until DATETIME(6) NULL,
    failure_code VARCHAR(64) NULL,
    failure_message VARCHAR(1000) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    KEY idx_task_queue (status, lease_until, created_at, task_id),
    KEY idx_task_operator (operator_id, created_at),
    CONSTRAINT fk_task_idempotency FOREIGN KEY (task_id) REFERENCES idempotency_record (task_id),
    CONSTRAINT ck_task_operation CHECK (operation IN ('MONTHLY','AGGREGATE')),
    CONSTRAINT ck_task_scope CHECK (scope_type IN ('ALL','BASE')),
    CONSTRAINT ck_task_status CHECK (status IN ('PENDING','RUNNING','SUCCEEDED','FAILED')),
    CONSTRAINT ck_task_lease CHECK (
        (lease_owner IS NULL AND lease_until IS NULL)
        OR (lease_owner IS NOT NULL AND lease_until IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- 独立核算时使用的本地输入快照。每次装载分配新 ID。
CREATE TABLE input_snapshot (
    snapshot_id VARCHAR(64) PRIMARY KEY,
    period_id VARCHAR(7) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    payload JSON NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    KEY idx_input_snapshot_scope (period_id, scope_type, scope_id, created_at, snapshot_id),
    CONSTRAINT fk_input_snapshot_period FOREIGN KEY (period_id) REFERENCES periods (period_id),
    CONSTRAINT ck_input_snapshot_scope CHECK (scope_type IN ('ALL','BASE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- 按周期和范围串行分配业务版本号。
ALTER TABLE calc_task ADD CONSTRAINT fk_task_input_snapshot
    FOREIGN KEY (input_snapshot_id) REFERENCES input_snapshot (snapshot_id);

CREATE TABLE version_counter (
    period_key VARCHAR(12) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    last_no INT NOT NULL,
    PRIMARY KEY (period_key, scope_type, scope_id),
    CONSTRAINT ck_version_counter CHECK (last_no >= 0),
    CONSTRAINT ck_version_counter_scope CHECK (scope_type IN ('ALL','BASE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE result_version (
    version_id VARCHAR(64) PRIMARY KEY,
    task_id VARCHAR(64) NOT NULL,
    period_key VARCHAR(12) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    business_version INT NOT NULL,
    calc_status VARCHAR(16) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE KEY uk_version_task (task_id),
    UNIQUE KEY uk_version_no (period_key, scope_type, scope_id, business_version),
    CONSTRAINT fk_version_task FOREIGN KEY (task_id) REFERENCES calc_task (task_id),
    CONSTRAINT ck_result_version_no CHECK (business_version > 0),
    CONSTRAINT ck_result_version_scope CHECK (scope_type IN ('ALL','BASE')),
    CONSTRAINT ck_result_version_status CHECK (calc_status IN ('CALCULATED','STALE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- 月度版本记录两类来源的逻辑引用，周期版本通过 aggregate_dependency 追溯。
CREATE TABLE input_manifest (
    version_id VARCHAR(64) PRIMARY KEY,
    personnel_snapshot_id VARCHAR(128) NOT NULL,
    event_snapshot_id VARCHAR(128) NOT NULL,
    personnel_version VARCHAR(128) NOT NULL,
    event_version VARCHAR(128) NOT NULL,
    personnel_hash VARCHAR(128) NOT NULL,
    event_hash VARCHAR(128) NOT NULL,
    personnel_count INT NOT NULL,
    event_count INT NOT NULL,
    CONSTRAINT fk_manifest_version FOREIGN KEY (version_id) REFERENCES result_version (version_id),
    CONSTRAINT ck_manifest_count CHECK (personnel_count >= 0 AND event_count >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE result_detail (
    version_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    base_id VARCHAR(64) NOT NULL,
    qualification VARCHAR(16) NOT NULL,
    group_code VARCHAR(16) NULL,
    approved_event_count INT NULL,
    event_points DECIMAL(18,2) NULL,
    attendance_points DECIMAL(18,2) NULL,
    raw_score DECIMAL(18,2) NULL,
    work_months INT NULL,
    raw_sum DECIMAL(18,2) NULL,
    bonus DECIMAL(18,2) NULL,
    total_score DECIMAL(18,2) NULL,
    flight_minutes INT NOT NULL,
    rank_no INT NULL,
    group_size INT NULL,
    grade CHAR(1) NULL,
    PRIMARY KEY (version_id, employee_id),
    KEY idx_detail_ranking (version_id, base_id, group_code, rank_no, employee_id),
    CONSTRAINT fk_detail_version FOREIGN KEY (version_id) REFERENCES result_version (version_id),
    CONSTRAINT ck_detail_counts CHECK (flight_minutes >= 0 AND approved_event_count >= 0
        AND work_months BETWEEN 0 AND 12),
    CONSTRAINT ck_detail_rank CHECK (
        (total_score IS NULL AND group_code IS NULL AND rank_no IS NULL AND group_size IS NULL AND grade IS NULL)
        OR (total_score IS NOT NULL AND group_code IS NOT NULL AND rank_no IS NOT NULL
            AND group_size IS NOT NULL AND rank_no BETWEEN 1 AND group_size
            AND grade IS NOT NULL AND grade IN ('A','B','C','D','E')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE result_source (
    version_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    source_json JSON NOT NULL,
    PRIMARY KEY (version_id, employee_id),
    CONSTRAINT fk_source_detail FOREIGN KEY (version_id, employee_id)
        REFERENCES result_detail (version_id, employee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE aggregate_dependency (
    aggregate_version_id VARCHAR(64) NOT NULL,
    monthly_version_id VARCHAR(64) NOT NULL,
    period_id VARCHAR(7) NOT NULL,
    base_id VARCHAR(64) NOT NULL,
    PRIMARY KEY (aggregate_version_id, period_id, base_id),
    KEY idx_dependency_month (monthly_version_id, base_id),
    CONSTRAINT fk_dependency_aggregate FOREIGN KEY (aggregate_version_id) REFERENCES result_version (version_id),
    CONSTRAINT fk_dependency_month FOREIGN KEY (monthly_version_id) REFERENCES result_version (version_id),
    CONSTRAINT fk_dependency_period FOREIGN KEY (period_id) REFERENCES periods (period_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE audit_log (
    audit_id VARCHAR(64) PRIMARY KEY,
    actor_id VARCHAR(64) NOT NULL,
    action VARCHAR(32) NOT NULL,
    task_id VARCHAR(64) NOT NULL,
    trace_id VARCHAR(128) NOT NULL,
    occurred_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    KEY idx_audit_task (task_id, occurred_at),
    KEY idx_audit_trace (trace_id),
    CONSTRAINT fk_audit_task FOREIGN KEY (task_id) REFERENCES calc_task (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;
