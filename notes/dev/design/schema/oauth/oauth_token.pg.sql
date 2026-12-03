-- OAuth 2.0 issued token or authorization/device code (stored as SHA-256 hash)
create table if not exists oauth_token
(
  --region include(id, prefix=oat)
  id  text primary key default gen_type_id('oat'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  kind            text        not null check (kind in ('access_token', 'refresh_token', 'authorization_code', 'device_code')),
  grant_type      text,       -- e.g. authorization_code, refresh_token, device_code, client_credentials
  token_hash      text        not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
  oauth_client_id text        not null references oauth_client (id) on delete restrict,
  grant_id        text        references oauth_grant (id) on delete cascade,
  --region include(user, !required)
  user_id text references users (id) on delete cascade,
  --endregion
  user_code       text,       -- required for device_code flow
  poll_interval   int         check (poll_interval is null or poll_interval between 5 and 60),
  scopes          text[]      not null default '{}',
  payload         jsonb       not null default '{}'::jsonb,
  expires_at      timestamptz not null,
  consumed_at     timestamptz,
  revoked_at      timestamptz,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  check (kind not in ('refresh_token', 'authorization_code') or (grant_id is not null and user_id is not null)),
  check (kind <> 'device_code' or user_code is not null)
);
