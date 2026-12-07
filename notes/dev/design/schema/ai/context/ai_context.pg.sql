-- One autonomous or assisted AI Context (e.g. personal executive twin, team ops context)
create table if not exists ai_context
(
  --region include(id, prefix=aictx, tid)
  id  text primary key default gen_type_id('aictx'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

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

  key           text  not null check (check_key(key)),
  --region include(fields, title, summary, description)
  title       text not null default '',
  summary     text,
  description text,
  --endregion

  --region config
  mode      text  not null default 'DryRun' check (mode in ('Observe', 'DryRun', 'Assist', 'Autonomous')),
  identity  jsonb not null default '{}'::jsonb check (check_json_object(identity)),  -- self-identity aliases, persona, mention handles
  functions jsonb not null default '{}'::jsonb check (check_json_object(functions)), -- per-function ModelFunctionConf (classify/triage/draft/topic/plan/memory)
  policy    jsonb not null default '{}'::jsonb check (check_json_object(policy)),    -- confidence thresholds, auto-pipeline cadence, extension toggles
  --endregion config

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

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  unique (tid, id)
);

create unique index if not exists ai_context_tid_key_active
  on ai_context (tid, key) where deleted_at is null;

create index if not exists ai_context_owner_active
  on ai_context (tid, owner_id, updated_at desc) where deleted_at is null;
