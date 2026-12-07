-- First-class non-human principal (AI Agent, Worker, Bot, Integration, or Service)
create table if not exists service_account
(
  --region include(id, prefix=sa)
  id  text primary key default gen_type_id('sa'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  name         text   not null unique check (check_slug(name)), -- URL/DNS-safe identifier (e.g. support-triage, channel-sync)
  display_name text   not null,
  description  text,
  avatar_url   text,
  kind         text   not null default 'Service' check (kind in ('Service', 'Agent', 'Bot', 'Worker', 'Integration')),

  --region include(owner, generated, User, Team)
  owner_type    text check (owner_type in ('User', 'Team')),
  owner_id      text,
  owner_user_id text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  check ((owner_type is null) = (owner_id is null)),
  --endregion

  scopes       text[] not null default '{}' check (cardinality(scopes) <= 128), -- optional ceiling scopes for minted tokens
  last_used_at timestamptz,

  --region include(state, Active, Disabled, Archived, state_meta)
  state            text        not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  state_changed_at timestamptz not null default current_timestamp,
  state_reason     text,
  --endregion

  --region include(fields, managed_by, revision, metadata)
  managed_by text,
  revision   bigint not null default 1,
  metadata   jsonb  not null default '{}'::jsonb,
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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
