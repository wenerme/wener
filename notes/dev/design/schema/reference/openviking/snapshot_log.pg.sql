-- 文件系统 Git 快照日志，按 (service_name, account, branch, path, commit_oid) 追踪文件变更。
create table snapshot_log (
    id           bigint generated always as identity primary key,
    service_name text collate "C" not null check (octet_length(service_name) between 1 and 64),
    account      text collate "C" not null check (octet_length(account) <= 64),
    branch       text collate "C" not null check (octet_length(branch) <= 128),
    path         text collate "C" not null check (octet_length(path) between 1 and 2048),
    commit_oid   text collate "C" not null check (commit_oid ~ '^[0-9a-fA-F]{40}$'),
    created_at   timestamptz not null default current_timestamp
);

create unique index uniq_snapshot_log_path_commit on snapshot_log (service_name, account, branch, path, commit_oid);
create index idx_snapshot_log_lookup on snapshot_log (service_name, account, branch, path, id desc);
create index idx_snapshot_log_latest on snapshot_log (service_name, account, branch, id desc);
create index idx_snapshot_log_commit on snapshot_log (service_name, account, branch, commit_oid);
