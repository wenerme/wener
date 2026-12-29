-- Native Linear IssueHistory nodes, not webhook delivery records.
create table if not exists linear_issue_history
(
  --region include(id, prefix=linhist, tid)
  id  text primary key default gen_type_id('linhist'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  linear_workspace_id text not null,
  rid                 text not null check (btrim(rid) <> ''),

  issue_rid         text,
  actor_rid         text,
  from_state_rid    text,
  to_state_rid      text,
  from_team_rid     text,
  to_team_rid       text,
  from_project_rid  text,
  to_project_rid    text,
  from_assignee_rid text,
  to_assignee_rid   text,
  source_created_at  timestamptz,
  source_updated_at  timestamptz,
  source_archived_at timestamptz,
  trashed           boolean,
  raw               jsonb not null,
  observed_at       timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, linear_workspace_id, rid),
  foreign key (tid, linear_workspace_id) references linear_workspace (tid, id)
);

create index if not exists linear_issue_history_issue_idx
  on linear_issue_history (tid, linear_workspace_id, issue_rid, source_created_at, rid);
