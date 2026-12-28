-- V7 及之前，普通重算可能留下多个不同来源仍为 CALCULATED 的月度版本。
-- 本地以登记快照顺序为准，远程以成功提交的业务版本号为准。相同来源的重复核算仍可引用。
WITH active_months AS (
    SELECT v.version_id,
           FIRST_VALUE(v.version_id) OVER (
               PARTITION BY v.period_key, v.scope_type, v.scope_id, t.remote_input
               ORDER BY s.created_at DESC, s.snapshot_id DESC, v.business_version DESC
           ) AS latest_id
    FROM result_version v
    JOIN input_manifest m ON m.version_id = v.version_id
    JOIN calc_task t ON t.task_id = v.task_id
    LEFT JOIN input_snapshot s ON s.snapshot_id = t.input_snapshot_id
    WHERE v.calc_status = 'CALCULATED'
)
UPDATE result_version v
JOIN active_months a ON a.version_id = v.version_id
JOIN input_manifest old_input ON old_input.version_id = a.version_id
JOIN input_manifest latest ON latest.version_id = a.latest_id
SET v.calc_status = 'STALE'
WHERE old_input.personnel_version <> latest.personnel_version
   OR old_input.event_version <> latest.event_version
   OR old_input.personnel_hash <> latest.personnel_hash
   OR old_input.event_hash <> latest.event_hash;

-- 保留已公示版本、来源明细及原依赖，只更新后续核算与核验使用的状态。
UPDATE result_version a
JOIN aggregate_dependency d ON d.aggregate_version_id = a.version_id
JOIN result_version m ON m.version_id = d.monthly_version_id
SET a.calc_status = 'STALE'
WHERE m.calc_status = 'STALE' AND a.calc_status = 'CALCULATED';
