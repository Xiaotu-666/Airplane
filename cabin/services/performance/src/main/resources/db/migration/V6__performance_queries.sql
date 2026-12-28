-- 原主键继续约束一个版本内每位员工只有一条结果。外部明细链接使用稳定的行 ID。
ALTER TABLE result_detail
    ADD COLUMN result_id BIGINT NOT NULL AUTO_INCREMENT,
    ADD UNIQUE INDEX uk_result_id (result_id),
    ADD INDEX idx_detail_employee (employee_id,version_id);

-- 仅接收 workflow 已完成的公示状态，用于员工可见性与正式统计。
CREATE TABLE performance_publication (
    version_id VARCHAR(64) PRIMARY KEY,
    publication_id VARCHAR(64) NOT NULL UNIQUE,
    status VARCHAR(16) NOT NULL,
    revision INT NOT NULL,
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    FOREIGN KEY (version_id) REFERENCES result_version(version_id),
    CHECK (status IN ('PUBLICIZED','FINALIZED','SUPERSEDED')),
    CHECK (revision > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;

-- 只持久化导出条件和确定版本，下载时重新授权并按相同条件生成 CSV。
CREATE TABLE result_export (
    task_id VARCHAR(64) PRIMARY KEY,
    operator_id VARCHAR(64) NOT NULL,
    idempotency_key VARCHAR(128) NOT NULL,
    request_hash CHAR(64) NOT NULL,
    filters JSON NOT NULL,
    version_id VARCHAR(64) NOT NULL,
    expires_at DATETIME(6) NOT NULL,
    UNIQUE KEY uk_export_request (operator_id,idempotency_key),
    FOREIGN KEY (version_id) REFERENCES result_version(version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;
