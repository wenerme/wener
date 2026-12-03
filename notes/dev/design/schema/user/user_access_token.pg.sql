create table if not exists user_access_token
(
  --region include(id, prefix=uat)
  id  text primary key default gen_type_id('uat'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(user)
  user_id text not null references users (id) on delete cascade,
  --endregion

  name         text        not null,
  token_hash   text        not null unique,
  token_prefix text        not null,
  scopes       text[]      not null default '{}',
  expires_at   timestamptz,
  last_used_at timestamptz,
  revoked_at   timestamptz,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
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
