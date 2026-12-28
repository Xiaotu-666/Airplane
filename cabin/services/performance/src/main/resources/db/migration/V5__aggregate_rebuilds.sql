-- 自动汇总以原周期版本为锚点，领取任务后再解析已更正的月度依赖。
ALTER TABLE calc_task
    ADD COLUMN rebuild_version_id VARCHAR(64) NULL,
    ADD CONSTRAINT fk_rebuild_origin FOREIGN KEY (rebuild_version_id) REFERENCES result_version(version_id),
    ADD INDEX idx_rebuild_queue (period_key,scope_type,scope_id,status,operator_id,requested_team_id);

ALTER TABLE input_manifest
    ADD COLUMN personnel_watermarks JSON NULL,
    ADD COLUMN event_watermarks JSON NULL;
