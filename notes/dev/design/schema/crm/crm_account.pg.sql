-- Organization / enterprise customer account
create table if not exists crm_account
(
  --region include(id, prefix=acc, eid, vendor)
  id  text primary key default gen_type_id('acc'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  code         text        unique,
  display_name text,
  full_name    text,
  uscc         text        unique, -- unified social credit code / registration number
  verified_at  timestamptz,

  --region include(fields, tags, notes)
  tags  text[] not null default '{}',
  notes text,
  --endregion

  --region include(state, Active, Disabled, Archived, status, status_default=Active)
  state                text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  status               text not null default 'Active',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion

  --region include(owner, generated)
  owner_type               text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  check ((owner_type is null) = (owner_id is null)),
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

  --region include(constraints, vendor)
  unique (cid, rid)
  --endregion
);
