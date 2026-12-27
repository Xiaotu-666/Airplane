CREATE TABLE publication_guard (
    guard_id VARCHAR(64) PRIMARY KEY,
    command_id VARCHAR(64) NOT NULL UNIQUE,
    owner VARCHAR(64) NOT NULL,
    period_id VARCHAR(7) NOT NULL,
    scope_type VARCHAR(8) NOT NULL,
    scope_id VARCHAR(64) NOT NULL,
    source_version CHAR(64) NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'HELD',
    terminal_status VARCHAR(16),
    acquired_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    released_at DATETIME(6),
    KEY idx_guard_recovery(status,acquired_at),
    CHECK (status IN ('HELD','RELEASED')),
    CHECK (terminal_status IN ('COMMITTED','ABORTED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs;
