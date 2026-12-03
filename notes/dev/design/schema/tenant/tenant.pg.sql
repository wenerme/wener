create table if not exists tenant
(
  --region include(id, prefix=ten)
  id  text primary key default gen_type_id('ten'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  slug         text not null unique,
  display_name text not null,
  full_name    text,
  plan         text not null default 'dev',
  data_region  text,
  timezone     text not null default 'Asia/Shanghai',

  --region include(state, Active, Disabled, Archived, state_meta)
  state            text        not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  state_changed_at timestamptz not null default current_timestamp,
  state_reason     text,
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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
