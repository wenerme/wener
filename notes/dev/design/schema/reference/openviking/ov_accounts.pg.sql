-- 多租户账号主表，按 service_name 隔离部署实例。
create table ov_accounts (
    account_pk                bigserial primary key,
    service_name              varchar(255) collate "C" not null,
    account_id                varchar(255) collate "C" not null,
    created_at                timestamptz default current_timestamp(6) not null,
    deletion_task_id          varchar(64),                 -- 非空表示处于异步级联删除中
    deletion_owner_account_id varchar(255) collate "C",
    deletion_owner_user_id    varchar(255) collate "C",
    constraint uq_ov_accounts_account_identity unique (service_name, account_id),
    constraint uq_ov_accounts_account_service_pk unique (service_name, account_pk)
);

create index ix_ov_accounts_account_created on ov_accounts (service_name, created_at, account_id);
create index ix_ov_accounts_account_deletion on ov_accounts (service_name, deletion_task_id);
