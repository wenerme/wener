-- 任务执行事件流（有界历史，最多 64 条 / 32KB），通过 seq 保持任务内有序。
create table ov_tasks_execution_events (
    service_name     varchar(255) collate "C" not null,
    task_id          varchar(255) collate "C" not null,
    seq              integer not null,
    recorded_at      varchar(64)  collate "C" not null, -- ISO-8601 UTC 时间戳
    kind             varchar(64)  collate "C" not null, -- created | stage_changed | waiting_for_descendants 等
    status           varchar(16)  collate "C" not null,
    stage            varchar(128),
    operation        text,
    error            text,
    dropped_count    integer not null default 0,        -- 超出上限被淘汰的旧事件计数
    started_mid_task boolean not null default false,    -- 事件记录是否中途才开启
    primary key (service_name, task_id, seq)
);
