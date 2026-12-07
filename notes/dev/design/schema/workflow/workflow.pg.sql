-- Stable identity of a code-defined workflow; the executable lives in a revision.
create table if not exists workflow
(
  --region include(id, prefix=wf, tid)
  id  text primary key default gen_type_id('wf'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  key text not null check (check_key(key)),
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

  unique (tid, id)
);

create unique index if not exists workflow_owner_key_active_key on workflow (tid, owner_id, key) where deleted_at is null;
