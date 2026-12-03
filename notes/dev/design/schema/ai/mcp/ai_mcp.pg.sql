-- AI MCP server definition or owner copy
create table if not exists ai_mcp
(
  --region include(id, prefix=aimcp)
  id  text primary key default gen_type_id('aimcp'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  source_entity_id       text   references ai_mcp (id),
  source_entity_revision bigint,
  name                   text   not null,
  --region include(fields, version)
  version text not null default '0.0.0',
  --endregion
  title                  text,
  description            text,
  --region include(fields, tags)
  tags text[] not null default '{}',
  --endregion

  transport              text   check (transport in ('StreamableHttp', 'Sse', 'Stdio')),
  url                    text,
  headers                jsonb  not null default '{}'::jsonb,
  command                text,
  args                   text[] not null default '{}',
  config                 jsonb  not null default '{}'::jsonb,

  tools                  text[] not null default '{}',
  service_schema         jsonb,

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion

  --region include(owner)
  owner_type text,
  owner_id   text,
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
