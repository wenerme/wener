-- Tenant-local scope for work and related resources.
create table if not exists project
(
  --region include(id, prefix=prj, tid)
  id  text primary key default gen_type_id('prj'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  parent_id   text,
  key         text not null check (check_key(key)),
  title       text not null check (btrim(title) <> ''),
  description text,

  --region include(owner, required, generated)
  owner_type               text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text not null,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  --endregion

  --region include(state)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  unique (tid, key),
  unique (tid, id),
  foreign key (tid, parent_id) references project (tid, id),
  check (parent_id <> id)
);

create index if not exists project_owner_idx on project (tid, owner_id) where deleted_at is null;
create index if not exists project_parent_idx on project (tid, parent_id, key) where deleted_at is null;
