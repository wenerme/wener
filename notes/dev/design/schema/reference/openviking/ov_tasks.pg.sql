-- 异步任务主表，按 service_name 做多实例隔离。
create table ov_tasks (
    service_name        varchar(255) collate "C" not null,
    task_id             varchar(255) collate "C" not null,
    task_type           varchar(255) collate "C" not null,
    status              varchar(16)  collate "C" not null, -- pending | running | cancelling | completed | failed | cancelled
    created_at          double precision not null,         -- epoch seconds
    updated_at          double precision not null,
    resource_id         text         collate "C",
    resource_id_hash    varchar(64)  collate "C",          -- 长 resource_id 的 SHA-256，用于 B-tree 索引
    account_id          varchar(255) collate "C" not null,
    user_id             varchar(255) collate "C" not null,
    meta                jsonb,                             -- 任务元信息与请求快照
    stage               varchar(255),                      -- 当前阶段名
    result              jsonb,                             -- 任务输出结果
    error               text,
    auth                jsonb,                             -- 私有执行凭据上下文（对外查询不返回）
    processing_seconds  double precision,                  -- 关联 work 实际执行区间并集耗时
    reject_if_active    boolean not null default false,
    is_internal         boolean not null default false,
    active_business_key varchar(64)  collate "C",          -- 活跃期业务去重键；终态置 NULL 释放唯一约束
    primary key (service_name, task_id),
    constraint uq_ov_tasks_active_business_key unique (service_name, active_business_key)
);

create index ix_ov_tasks_account_created on ov_tasks (service_name, account_id, created_at, task_id);
create index ix_ov_tasks_acct_internal_created on ov_tasks (service_name, account_id, is_internal, created_at);
create index ix_ov_tasks_acct_resource_created on ov_tasks (service_name, account_id, resource_id_hash, created_at);
create index ix_ov_tasks_acct_status_created on ov_tasks (service_name, account_id, status, created_at);
create index ix_ov_tasks_acct_type_created on ov_tasks (service_name, account_id, task_type, created_at);
create index ix_ov_tasks_created on ov_tasks (service_name, created_at, task_id);
create index ix_ov_tasks_expiry on ov_tasks (service_name, status, updated_at, task_id);
create index ix_ov_tasks_owner on ov_tasks (service_name, account_id, user_id);
create index ix_ov_tasks_owner_created on ov_tasks (service_name, account_id, user_id, created_at);
create index ix_ov_tasks_owner_internal_created on ov_tasks (service_name, account_id, user_id, is_internal, created_at);
