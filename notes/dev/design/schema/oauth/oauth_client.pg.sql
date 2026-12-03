-- OAuth 2.0 / OIDC authorization server client registration
create table if not exists oauth_client
(
  --region include(id, prefix=oac)
  id  text primary key default gen_type_id('oac'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  client_id           text   not null unique,
  --region include(fields, title, description)
  title       text not null default '',
  description text,
  --endregion
  client_type         text   not null default 'Public' check (client_type in ('Public', 'Confidential')),
  application_type    text   not null default 'Web' check (application_type in ('Web', 'Native')),
  consent_mode        text   not null default 'Once' check (consent_mode in ('Always', 'Once', 'Implicit')),
  client_secret_hash  text   check (client_secret_hash is null or client_secret_hash ~ '^[0-9a-f]{64}$'),
  allowed_grant_types text[] not null default '{authorization_code,refresh_token}',
  redirect_uris       text[] not null default '{}',
  allowed_scopes      text[] not null default '{}',

  --region include(state, Active, Disabled, Archived)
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

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  check (
    (client_type = 'Confidential' and client_secret_hash is not null)
      or (client_type = 'Public' and client_secret_hash is null)
  )
);
