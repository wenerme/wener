-- 每次编译冻结公开入参；状态、快照与结果随执行推进写回同一行。
create table ov_compile_runs (
    config_id         bigint not null,
    task_id           varchar(68)  collate "C" not null, -- cmp_<32~64 hex>
    actor_user_id     varchar(255) collate "C" not null check (actor_user_id ~ '^[A-Za-z0-9_.@-]+$'),
    status            varchar(16)  collate "C" not null,
    created_at        double precision not null,
    started_at        double precision null,
    finished_at       double precision null,
    "trigger"         varchar(16)  collate "C" not null, -- manual | scheduled
    mode              varchar(16)  collate "C" null,     -- full | incremental 等
    base_snapshot     varchar(255) collate "C" null,     -- 增量 diff 的基线 commit
    start_snapshot    varchar(255) collate "C" null,     -- 本次执行开始时的快照
    finish_snapshot   varchar(255) collate "C" null,     -- 本次执行完成后的产物快照
    skill_snapshot_id varchar(255) collate "C" null,     -- 编译所用 Skill 的快照版本
    params            jsonb not null,                    -- 冻结的公开入参快照
    result            jsonb null,
    error             text  null,
    primary key (config_id, task_id)
);

create index ix_ov_compile_runs_history on ov_compile_runs (config_id, created_at, task_id);
create index ix_ov_compile_runs_expiry on ov_compile_runs (finished_at, config_id, task_id);
