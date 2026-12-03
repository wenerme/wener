create table if not exists system_setting
(
  --region include(id, prefix=sysset)
  id  text primary key default gen_type_id('sysset'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  env    text  not null default 'global',
  key    text  not null,
  value  jsonb not null,
  schema jsonb not null default '{}'::jsonb,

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

  unique (env, key)
);
