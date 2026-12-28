-- 来源服务按结果版本和组织范围上报统计值。不同范围、不同时间的值不加总。
CREATE TABLE dashboard_indicator (
    version_id VARCHAR(64) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    provider VARCHAR(16) NOT NULL,
    amount INT NOT NULL,
    observed_at DATETIME(6) NOT NULL,
    PRIMARY KEY (version_id,scope_type,scope_id,provider),
    FOREIGN KEY (version_id) REFERENCES result_version(version_id),
    CHECK (scope_type IN ('ALL','BASE','TEAM')),
    CHECK (provider IN ('event','personnel','workflow')),
    CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;
