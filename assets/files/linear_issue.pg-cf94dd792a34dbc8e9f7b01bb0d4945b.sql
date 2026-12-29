create table if not exists linear_issue
(
  --region include(id, prefix=linissue, tid)
  id  text primary key default gen_type_id('linissue'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  linear_workspace_id text not null,
  rid                 text not null check (btrim(rid) <> ''),

  identifier        text,
  title             text,
  description       text,
  url               text,
  priority          double precision,
  team_rid          text,
  project_rid       text,
  state_rid         text,
  parent_rid        text,
  creator_rid       text,
  assignee_rid      text,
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

create index if not exists linear_issue_team_state_idx
  on linear_issue (tid, linear_workspace_id, team_rid, state_rid);

create index if not exists linear_issue_project_idx
  on linear_issue (tid, linear_workspace_id, project_rid);
