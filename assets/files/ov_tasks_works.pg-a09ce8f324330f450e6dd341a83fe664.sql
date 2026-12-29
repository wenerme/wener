-- 任务拆分的子工作项，记录入队、执行耗时、产出数量与重试状态（无物理外键）。
create table ov_tasks_works (
    service_name  varchar(255) collate "C" not null,
    task_id       varchar(255) collate "C" not null,
    work_id       varchar(255) collate "C" not null,
    account_id    varchar(255) collate "C" not null,
    user_id       varchar(255) collate "C" not null,
    queue_name    varchar(255) collate "C" not null,
    state         varchar(16)  collate "C" not null, -- pending | running | done | failed | cancelled
    requeue_count integer not null default 0,
    error         text,
    errors        jsonb,                             -- 失败明细列表（最多保留 100 条）
    context_count integer not null default 0,        -- 本工作项处理的上下文数量
    enqueued_at   double precision not null,
    started_at    double precision,
    finished_at   double precision,
    updated_at    double precision not null,
    primary key (service_name, task_id, work_id)
);

create index ix_ov_tasks_works_owner on ov_tasks_works (service_name, account_id, user_id);
create index ix_ov_tasks_works_queue on ov_tasks_works (service_name, task_id, queue_name);
create index ix_ov_tasks_works_state on ov_tasks_works (service_name, task_id, state);
