ALTER TABLE export_task
    ADD COLUMN authority_hash CHAR(64),
    ADD COLUMN version_id CHAR(64),
    ADD COLUMN row_count INT,
    ADD INDEX idx_export_expiry (expires_at);

-- 临时文件和主体范围可清理，任务元数据和业务审计继续保留。
CREATE TABLE personnel_export_file (
    task_id VARCHAR(64) PRIMARY KEY,
    employee_ids JSON NOT NULL,
    content MEDIUMBLOB NOT NULL,
    FOREIGN KEY (task_id) REFERENCES export_task(task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;
