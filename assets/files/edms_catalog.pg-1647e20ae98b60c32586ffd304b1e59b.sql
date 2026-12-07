-- Archival catalog and its description and browsing settings.
create table if not exists edms_catalog
(
  --region include(id, prefix=edmscat, tid)
  id  text primary key default gen_type_id('edmscat'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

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

  description_config jsonb not null default '{}'::jsonb check (check_json_object(description_config)),
  explorer_config    jsonb not null default '{}'::jsonb check (check_json_object(explorer_config)),

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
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
  unique (tid, id)
);
