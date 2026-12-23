-- CABIN-1.1 人员领域基础结构。业务编码沿用数据包，时刻以 UTC 存储。
CREATE TABLE organizations (
    org_id VARCHAR(64) PRIMARY KEY,
    parent_id VARCHAR(64) NULL,
    org_type VARCHAR(16) NOT NULL,
    org_name VARCHAR(300) NOT NULL,
    version BIGINT NOT NULL DEFAULT 0,
    UNIQUE KEY uk_org_parent (org_id, parent_id),
    KEY idx_org_parent (parent_id),
    CONSTRAINT fk_org_parent FOREIGN KEY (parent_id) REFERENCES organizations (org_id),
    CONSTRAINT ck_org_type CHECK (org_type IN ('COMPANY','BASE','TEAM')),
    CONSTRAINT ck_org_root CHECK ((org_type = 'COMPANY' AND parent_id IS NULL)
        OR (org_type IN ('BASE','TEAM') AND parent_id IS NOT NULL)),
    CONSTRAINT ck_org_self CHECK (parent_id <> org_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE employees (
    employee_id VARCHAR(64) PRIMARY KEY,
    display_name VARCHAR(300) NOT NULL,
    base_id VARCHAR(64) NOT NULL,
    team_id VARCHAR(64) NOT NULL,
    qualification VARCHAR(16) NOT NULL,
    hire_date DATE NOT NULL,
    status VARCHAR(16) NOT NULL,
    version BIGINT NOT NULL DEFAULT 0,
    KEY idx_employee_scope (base_id, team_id, qualification, status, employee_id),
    CONSTRAINT fk_employee_base FOREIGN KEY (base_id) REFERENCES organizations (org_id),
    CONSTRAINT fk_employee_team_base FOREIGN KEY (team_id, base_id)
        REFERENCES organizations (org_id, parent_id),
    CONSTRAINT ck_employee_qualification CHECK (qualification IN ('MANAGER','CABIN','CREW','PROBATION','TRAINEE')),
    CONSTRAINT ck_employee_status CHECK (status IN ('ACTIVE','INACTIVE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE assignments (
    assignment_id VARCHAR(64) PRIMARY KEY,
    employee_id VARCHAR(64) NOT NULL,
    home_base_id VARCHAR(64) NOT NULL,
    destination_base_id VARCHAR(64) NOT NULL,
    position_code VARCHAR(16) NOT NULL,
    start_at DATETIME(6) NOT NULL,
    end_at DATETIME(6) NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'DRAFT',
    submitter_id VARCHAR(64) NULL,
    source_kind VARCHAR(16) NOT NULL DEFAULT 'ONLINE',
    version BIGINT NOT NULL DEFAULT 0,
    KEY idx_assignment_overlap (employee_id, status, start_at, end_at),
    KEY idx_assignment_home (home_base_id, start_at),
    CONSTRAINT fk_assignment_employee FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    CONSTRAINT fk_assignment_home FOREIGN KEY (home_base_id) REFERENCES organizations (org_id),
    CONSTRAINT fk_assignment_destination FOREIGN KEY (destination_base_id) REFERENCES organizations (org_id),
    CONSTRAINT ck_assignment_bases CHECK (home_base_id <> destination_base_id),
    CONSTRAINT ck_assignment_interval CHECK (start_at <= end_at),
    CONSTRAINT ck_assignment_position CHECK (position_code IN ('MANAGER','CABIN','CREW','PROBATION','TRAINEE')),
    CONSTRAINT ck_assignment_status CHECK (status IN ('DRAFT','SUBMITTED','APPROVED','REJECTED','CANCELLED')),
    CONSTRAINT ck_assignment_source CHECK (source_kind IN ('SEED','ONLINE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE assignment_reviews (
    review_id VARCHAR(64) PRIMARY KEY,
    assignment_id VARCHAR(64) NOT NULL,
    actor_id VARCHAR(64) NOT NULL,
    action VARCHAR(16) NOT NULL,
    from_status VARCHAR(16) NOT NULL,
    to_status VARCHAR(16) NOT NULL,
    comment VARCHAR(1000) NULL,
    expected_version BIGINT NOT NULL,
    reviewed_at DATETIME(6) NOT NULL,
    trace_id VARCHAR(128) NOT NULL,
    KEY idx_assignment_review_history (assignment_id, reviewed_at, review_id),
    CONSTRAINT fk_review_assignment FOREIGN KEY (assignment_id) REFERENCES assignments (assignment_id),
    CONSTRAINT ck_assignment_review_action CHECK (action IN ('SUBMIT','APPROVE','REJECT','CANCEL'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE attendance (
    attendance_id VARCHAR(64) PRIMARY KEY,
    employee_id VARCHAR(64) NOT NULL,
    period_id VARCHAR(7) NOT NULL,
    active_revision_id VARCHAR(64) NULL,
    version BIGINT NOT NULL DEFAULT 0,
    UNIQUE KEY uk_attendance_employee_period (employee_id, period_id),
    KEY idx_attendance_period (period_id, employee_id),
    CONSTRAINT fk_attendance_employee FOREIGN KEY (employee_id) REFERENCES employees (employee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

CREATE TABLE attendance_revision (
    revision_id VARCHAR(64) PRIMARY KEY,
    attendance_id VARCHAR(64) NOT NULL,
    revision_no BIGINT NOT NULL,
    previous_revision_id VARCHAR(64) NULL,
    duty_days INT NOT NULL,
    absence_days INT NOT NULL,
    flight_minutes INT NOT NULL,
    flight_count INT NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'DRAFT',
    reason VARCHAR(1000) NULL,
    appeal_id VARCHAR(64) NULL,
    created_by VARCHAR(64) NULL,
    reviewed_by VARCHAR(64) NULL,
    reviewed_at DATETIME(6) NULL,
    review_comment VARCHAR(1000) NULL,
    source_kind VARCHAR(16) NOT NULL DEFAULT 'ONLINE',
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    version BIGINT NOT NULL DEFAULT 0,
    UNIQUE KEY uk_attendance_revision_no (attendance_id, revision_no),
    UNIQUE KEY uk_attendance_revision_owner (attendance_id, revision_id),
    KEY idx_attendance_revision_appeal (appeal_id),
    CONSTRAINT fk_revision_attendance FOREIGN KEY (attendance_id) REFERENCES attendance (attendance_id),
    CONSTRAINT fk_revision_previous FOREIGN KEY (attendance_id, previous_revision_id)
        REFERENCES attendance_revision (attendance_id, revision_id),
    CONSTRAINT ck_revision_no CHECK (revision_no >= 1),
    CONSTRAINT ck_revision_counts CHECK (duty_days >= 0 AND absence_days >= 0
        AND duty_days <= 31 AND absence_days <= 31 AND duty_days + absence_days <= 31
        AND flight_minutes >= 0 AND flight_count >= 0),
    CONSTRAINT ck_revision_status CHECK (status IN ('DRAFT','SUBMITTED','APPROVED','REJECTED','CANCELLED')),
    CONSTRAINT ck_revision_source CHECK (source_kind IN ('SEED','ONLINE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- 指针只能引用同一考勤主记录的修订。审核状态与实际周期天数在业务事务内校验。
ALTER TABLE attendance ADD CONSTRAINT fk_attendance_active_revision
    FOREIGN KEY (attendance_id, active_revision_id)
    REFERENCES attendance_revision (attendance_id, revision_id);
