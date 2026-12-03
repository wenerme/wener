-- Better Auth style account binding: maps credential (password) or external OAuth/OIDC provider account to users(id)
create table if not exists auth_account
(
  --region include(id, prefix=authacc, eid, vendor)
  id  text primary key default gen_type_id('authacc'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  --region include(user, on_delete=cascade)
  user_id text not null references users (id) on delete cascade,
  --endregion

  --region identity
  provider_id              text        not null, -- e.g. credential, github, google, feishu, oidc
  account_id               text        not null, -- provider-scoped account id (or user_id for credential)
  password_hash            text,                 -- only populated when provider_id = 'credential'
  profile                  jsonb       not null default '{}'::jsonb,
  linked_at                timestamptz not null default current_timestamp,
  last_login_at            timestamptz,
  --endregion identity

  --region oauth_tokens
  access_token             text,                 -- encrypted/protected upstream token when acting as OAuth client
  refresh_token            text,
  id_token                 text,
  access_token_expires_at  timestamptz,
  refresh_token_expires_at timestamptz,
  scope                    text,
  --endregion oauth_tokens

  --region include(state, Active, Disabled, Archived)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  --region include(constraints, vendor)
  unique (cid, rid),
  --endregion

  unique (provider_id, account_id)
);
