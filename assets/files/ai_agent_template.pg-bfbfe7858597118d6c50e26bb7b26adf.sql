create table if not exists ai_agent_template
(
  --region include(id, prefix=aiat)
  id  text primary key default gen_type_id('aiat'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  source_entity_id         text        references ai_agent_template (id),
  source_entity_revision   bigint,
  key                      text,
  version                  text        not null default '0.0.0',

  title                    text        not null default '',
  description              text,

  system_prompt            text,
  system_prompt_template   text,
  instructions             text[],
  input_schema             jsonb       not null default '{}'::jsonb,
  output_schema            jsonb       not null default '{}'::jsonb,

  model                    text,
  workspace_id             text,
  workspace_path           text,

  channel_id               text        references channel (id),
  channel_options          jsonb,
  channel_options_revision integer     not null default 0,
  channel_state            jsonb,

  skills                   jsonb,
  tools                    jsonb,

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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
