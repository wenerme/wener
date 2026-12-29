create table if not exists linear_workflow_state
(
  --region include(id, prefix=linstate, tid)
  id  text primary key default gen_type_id('linstate'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  linear_workspace_id text not null,
  rid                 text not null check (btrim(rid) <> ''),

  team_rid          text,
  name              text,
  type              text,
  position          double precision,
  source_created_at  timestamptz,
  source_updated_at  timestamptz,
  source_archived_at timestamptz,
  raw               jsonb not null,
  observed_at       timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, linear_workspace_id, rid),
  foreign key (tid, linear_workspace_id) references linear_workspace (tid, id)
);

create index if not exists linear_workflow_state_team_idx
  on linear_workflow_state (tid, linear_workspace_id, team_rid, position);
