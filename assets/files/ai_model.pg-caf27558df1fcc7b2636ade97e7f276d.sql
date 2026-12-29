create table if not exists ai_model
(
  --region include(id, prefix=aim)
  id  text primary key default gen_type_id('aim'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
  --endregion
  provider_id         text   references ai_model_provider (id),

  name                text   not null,
  upstream_model_name text,
  title               text,
  description         text,
  inputs              text[] not null default '{text}',
  outputs             text[] not null default '{text}',
  apis                text[] not null default '{}',
  context_window      bigint,
  max_tokens          bigint,
  capabilities        jsonb  not null default '{}'::jsonb check (check_json_object(capabilities)),
  config              jsonb  not null default '{}'::jsonb,

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion

  --region include(state, Active, Disabled)
  state text not null default 'Active' check (state in ('Active', 'Disabled')),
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
