-- Configured MCP server instance and its observed runtime state
create table if not exists ai_mcp
(
  --region include(id, prefix=aimcp)
  id  text primary key default gen_type_id('aimcp'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  template_id       text   references ai_mcp_template (id) on delete set null,
  template_revision bigint, -- revision used to initialize the instance configuration
  name              text   not null,
  title             text,
  description       text,
  --region include(fields, tags)
  tags text[] not null default '{}',
  --endregion

  --region connection
  transport text   check (transport in ('StreamableHttp', 'Sse', 'Stdio')),
  url       text,
  headers   jsonb  not null default '{}'::jsonb,
  command   text,
  args      text[] not null default '{}',
  config    jsonb  not null default '{}'::jsonb,
  --endregion connection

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

  --region runtime
  --region include(status, Unknown, Ready, Unavailable)
  status text not null default 'Unknown' check (status in ('Unknown', 'Ready', 'Unavailable')),
  --endregion
  tools              text[] not null default '{}', -- latest discovered tools
  service_schema     jsonb, -- latest discovered service schema
  last_checked_at    timestamptz,
  last_error_at      timestamptz,
  last_error_code    text,
  last_error_message text,
  --endregion runtime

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
