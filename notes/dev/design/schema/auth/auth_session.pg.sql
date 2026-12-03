-- Stateful login session storing only token hash (never plaintext)
create table if not exists auth_session
(
  --region include(id, prefix=authses)
  id  text primary key default gen_type_id('authses'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(user, on_delete=restrict)
  user_id text not null references users (id) on delete restrict,
  --endregion

  token_hash   text        not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
  expires_at   timestamptz not null,
  last_seen_at timestamptz,
  revoked_at   timestamptz,
  ip_address   text,
  user_agent   text,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  check (expires_at > created_at),
  check (revoked_at is null or revoked_at >= created_at)
);
