-- OAuth 2.0 user consent grant binding a user and an oauth_client
create table if not exists oauth_grant
(
  --region include(id, prefix=oag)
  id  text primary key default gen_type_id('oag'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(user)
  user_id text not null references users (id) on delete cascade,
  --endregion
  oauth_client_id   text        not null references oauth_client (id) on delete restrict,
  scopes            text[]      not null default '{}',
  payload           jsonb       not null default '{}'::jsonb,
  expires_at        timestamptz not null,
  revoked_at        timestamptz,
  revocation_reason text        check (revocation_reason is null or revocation_reason in ('User', 'Admin', 'Logout', 'Replay', 'ClientDisabled', 'UserDisabled', 'Protocol')),

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  check ((revoked_at is null) = (revocation_reason is null))
);
