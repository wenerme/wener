create table if not exists linear_project
(
  --region include(id, prefix=linproj, tid)
  id  text primary key default gen_type_id('linproj'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  linear_workspace_id text not null,
  rid                 text not null check (btrim(rid) <> ''),

  name              text,
  description       text,
  status_rid        text,
  url               text,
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
