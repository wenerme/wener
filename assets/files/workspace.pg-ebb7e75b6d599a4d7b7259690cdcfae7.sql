-- Persistent workspace backed by a backend root or a directory within its parent workspace.
create table if not exists workspace
(
  --region include(id, prefix=wks)
  id  text primary key default gen_type_id('wks'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  key         text check (check_key(key)),
  title       text not null check (btrim(title) <> ''),
  description text,

  --region location
  parent_id text references workspace (id) on delete restrict,
  path      text check (check_path(path) and path collate "C" !~ '^(/|[A-Za-z]:)'), -- relative to the parent workspace root, or the backend root if there is no parent
  --endregion location

  --region backend
  type    text not null default 'Virtual' check (type in ('Virtual', 'Cloud', 'Remote')),
  host_id text references device (id) on delete restrict, -- managed host for a Remote workspace
  --endregion backend

  --region runtime
  --region include(state, Unknown, Ready, Unavailable, Error)
  state text not null default 'Unknown' check (state in ('Unknown', 'Ready', 'Unavailable', 'Error')),
  --endregion
  state_reason    text,
  last_checked_at timestamptz,
  runtime         jsonb not null default '{}'::jsonb, -- latest backend observation, without credentials
  --endregion runtime

  --region include(owner, required, generated)
  owner_type               text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text not null,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  --endregion

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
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

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  check (parent_id <> id),
  check ((type = 'Remote') = (host_id is not null)),
  check (type <> 'Remote' or visibility = 'Private')
);

create unique index if not exists workspace_owner_key_active_key on workspace (owner_id, key) where deleted_at is null and key is not null;
create index if not exists workspace_owner_parent_idx on workspace (owner_id, parent_id) where deleted_at is null;
create index if not exists workspace_host_idx on workspace (host_id) where host_id is not null;
