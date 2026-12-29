-- AI Prompt template entity or owner copy
create table if not exists ai_prompt_template
(
  --region include(id, prefix=aip)
  id  text primary key default gen_type_id('aip'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  source_entity_id       text        references ai_prompt_template (id),
  source_entity_revision bigint,
  name                   text        not null,
  variant                text        not null default '',
  --region include(fields, version)
  version text not null default '0.0.0',
  --endregion
  title                  text,
  description            text,

  template               text        not null default '',
  model                  text,
  inputs                 text[],
  outputs                text[],
  input_defaults         jsonb       not null default '{}'::jsonb,
  example                jsonb,
  input_schema           jsonb,
  output_schema          jsonb,
  config                 jsonb       not null default '{}'::jsonb,
  tools                  jsonb       not null default '[]'::jsonb,
  partials               jsonb       not null default '{}'::jsonb,
  files                  jsonb,

  source_url             text,
  source_path            text,
  source_updated_at      timestamptz,

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion

  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
  --endregion

  --region include(state)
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

  unique (owner_type, owner_id, name, variant)
);
