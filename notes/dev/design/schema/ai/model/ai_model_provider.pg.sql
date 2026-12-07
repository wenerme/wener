create table if not exists ai_model_provider
(
  --region include(id, prefix=aimp)
  id  text primary key default gen_type_id('aimp'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
  --endregion
  --region include(fields, managed_by)
  managed_by text,
  --endregion

  name     text  not null,
  title    text  not null,
  api      text  not null default 'openai-chat-completions',
  base_url text  not null,
  api_key  text,
  headers  jsonb not null default '{}'::jsonb,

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
