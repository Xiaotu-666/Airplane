-- TEAM 在领取任务后解析为完整的 BASE。保留发起队别，用于授权与结果过滤。
ALTER TABLE calc_task
    DROP CHECK ck_task_scope,
    ADD CONSTRAINT ck_task_requested_scope CHECK (scope_type IN ('ALL','BASE','TEAM')),
    ADD COLUMN requested_team_id VARCHAR(64) NULL,
    ADD COLUMN remote_input BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN authorized_bases JSON NULL,
    ADD COLUMN original_version_id VARCHAR(64) NULL,
    ADD CONSTRAINT fk_correction_origin FOREIGN KEY (original_version_id) REFERENCES result_version(version_id);

ALTER TABLE result_detail ADD COLUMN team_id VARCHAR(64) NULL,
    ADD INDEX idx_detail_team (version_id,team_id,employee_id);

ALTER TABLE result_version
    ADD COLUMN replacement_version_id VARCHAR(64) NULL,
    ADD CONSTRAINT fk_version_replacement FOREIGN KEY (replacement_version_id) REFERENCES result_version(version_id);

ALTER TABLE idempotency_record
    DROP CHECK ck_idempotency_operation,
    ADD CONSTRAINT ck_request_operation CHECK (operation IN ('MONTHLY','AGGREGATE','CORRECTION','REBUILD'));
