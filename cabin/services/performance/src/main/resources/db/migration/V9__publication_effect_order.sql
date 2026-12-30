ALTER TABLE performance_publication
    ADD COLUMN start_ms BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN sequence_no BIGINT NOT NULL DEFAULT 0;
