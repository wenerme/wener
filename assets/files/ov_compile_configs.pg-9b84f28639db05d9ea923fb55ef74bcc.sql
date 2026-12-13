-- 知识编译的长期配置与增量进度表，按 (service_name, account_id, compile_name, owner_user_id) 唯一。
create table ov_compile_configs (
    config_id              bigint generated always as identity primary key,
    service_name           varchar(255) collate "C" not null,
    account_id             varchar(255) collate "C" not null check (account_id ~ '^[A-Za-z0-9_.@-]+$'),
    owner_user_id          varchar(255) collate "C" not null check (owner_user_id ~ '^[A-Za-z0-9_.@-]+$'),
    compile_name           varchar(64)  collate "C" not null,
    updated_by             varchar(255) collate "C" not null,
    source_uris            jsonb not null,             -- string[] 输入源 URI 列表
    target_uri             text  not null,             -- 编译产物目标目录 URI
    skill_uri              text  not null,             -- 使用的编译 Skill URI
    instruction            text  null,
    args                   jsonb not null,             -- 公开运行时参数
    auto_update            boolean not null,
    schedule_frequency     varchar(6)  collate "C" null, -- daily | weekly
    schedule_hour          smallint null,
    schedule_minute        smallint null,
    schedule_weekday       smallint null,              -- ISO weekday 1..7
    task_first_create_time double precision not null,
    last_run_time          double precision null,
    last_triggered_slot    varchar(40) collate "C" null, -- 防重复触发的调度时间槽
    next_triggered_slot    varchar(40) collate "C" null,
    progress               jsonb not null,             -- 增量基线（source_commit / processed_roots）
    execution_context      jsonb not null,             -- 执行身份、加密 private_args 与中断恢复标记
    constraint uq_ov_compile_configs_name
        unique (service_name, account_id, compile_name, owner_user_id)
);
