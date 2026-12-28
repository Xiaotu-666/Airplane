-- 两条领取路径按索引顺序各取一条，避免排序时锁住多个候选任务。
ALTER TABLE calc_task
    DROP INDEX idx_task_queue,
    ADD INDEX idx_task_pending (status, created_at, task_id),
    ADD INDEX idx_task_expired (status, lease_until, task_id);
