-- General polymorphic bearer access token (service account, client credentials, delegated grants)
create table if not exists access_token
(
  --region include(id, prefix=at)
  id  text primary key default gen_type_id('at'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  subject_type text        not null check (subject_type in ('User', 'Team', 'ServiceAccount', 'Client', 'Device')),
  subject_id   text        not null,
  grant_type   text        not null, -- e.g. ClientCredentials, Delegated, Internal
  token_type   text        not null default 'Bearer' check (token_type in ('Bearer')),
  token_hash   text        not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
  token_prefix text,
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

  check (cardinality(scopes) <= 128)
);
