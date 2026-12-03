create table if not exists ai_agent_session
(
  --region include(id, prefix=aias, eid)
  id  text primary key default gen_type_id('aias'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region include(user, on_delete=restrict)
  user_id text not null references users (id) on delete restrict,
  --endregion
  template_id             text        references ai_agent_template (id) on delete set null, -- optional informational source template
  agent_type              text, -- external agent type

  channel_conversation_id text        references channel_conversation (id),
  channel_thread_id       text,

  --region include(fields, title, description)
  title       text not null default '',
  description text,
  --endregion

  system_prompt           text,
  system_prompt_template  text,
  instructions            text[],

  model                   text,
  workspace_url           text,
  skills                  jsonb,
  tools                   jsonb,

  --region include(state, Active, Closed, Archived)
  state text not null default 'Active' check (state in ('Active', 'Closed', 'Archived')),
  --endregion
  last_message_at         timestamptz,
  closed_by               text,
  closed_at               timestamptz,

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
