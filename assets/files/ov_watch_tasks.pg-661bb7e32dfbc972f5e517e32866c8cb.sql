-- 外部资源/Connector 定时监视与增量同步调度表。
create table ov_watch_tasks (
    service_name        varchar(255) collate "C" not null,
    task_id             varchar(255) collate "C" not null,
    account_id          varchar(255) collate "C" not null,
    user_id             varchar(255) collate "C" not null,
    original_role       varchar(64)  not null,
    target_uri_hash     varchar(64)  not null,             -- 长 URI 哈希，用于等值索引
    target_uri_key      varchar(768) collate "C" not null, -- 截断前缀索引键
    target_uri          text         collate "C" null,     -- 完整目标 URI
    enabled             boolean not null,
    deleted             boolean not null default false,
    watch_interval      double precision not null,         -- 监视周期（分钟）
    next_run_at         double precision null,
    current_run_id      varchar(255) collate "C" null,
    run_started_at      double precision null,
    last_execution_time double precision null,
    last_task_id        varchar(255) collate "C" null,
    last_status         varchar(64)  null,
    last_error          text null,
    payload             json not null,                     -- 监视任务完整配置与 checkpoint（见 README TS 定义）
    connector           boolean not null default false,
    auth_state          text null,                         -- AES-GCM 密文，多节点共享 credential_encryption_key
    connector_states    text null,                         -- 外部 Connector 流同步状态
    created_at          double precision not null,
    updated_at          double precision not null,
    primary key (service_name, task_id)
);

create index ix_ov_watch_tasks_due on ov_watch_tasks (service_name, enabled, next_run_at);
create index ix_ov_watch_tasks_run on ov_watch_tasks (service_name, run_started_at);
create index ix_ov_watch_tasks_target on ov_watch_tasks (service_name, account_id, target_uri_hash);
-- 限制 UTF-8 B-tree 索引项宽度，长路径查询回表匹配完整 target_uri
create index ix_ov_watch_tasks_target_prefix on ov_watch_tasks (service_name, account_id, deleted, substr(target_uri_key, 1, 128));
create index ix_ov_watch_tasks_list_all on ov_watch_tasks (service_name, deleted, created_at, task_id);
create index ix_ov_watch_tasks_list on ov_watch_tasks (service_name, md5(account_id), md5(user_id), deleted, created_at, task_id);
