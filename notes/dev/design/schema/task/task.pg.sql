-- Configured task definition backed by a registered handler.
create table if not exists task
(
  --region include(id, prefix=task, tid)
  id  text primary key default gen_type_id('task'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  name text not null check (check_key(name)),
  --region include(fields, title, description)
  title       text not null default '',
  description text,
  --endregion

  --region include(owner, required, generated)
  owner_type               text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text not null,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  --endregion

  --region execution
  handler          text    not null check (check_key(handler)),
  default_input    jsonb   not null default '{}'::jsonb check (check_json_object(default_input)),
  input_schema     jsonb   check (check_json_object(input_schema)),
  output_schema    jsonb   check (check_json_object(output_schema)),
  default_priority integer not null default 0,
  max_attempts     integer not null default 1 check (max_attempts > 0),
  --endregion execution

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

  unique (tid, id),
  unique (tid, name)
);
