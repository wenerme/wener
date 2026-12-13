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

  --region adapter
  agent_type              text, -- registered adapter key; null uses the default adapter
  runtime_mode            text        not null default 'Native' check (runtime_mode in ('Native', 'External', 'StoreOnly')),
  history_source          text        not null default 'Platform' check (history_source in ('Platform', 'Runtime')),
  runtime_scope           text, -- stable namespace of the adapter binding
  runtime_session_id      text, -- session ID within the binding, not the current process or run ID
  checkpoint              jsonb       check (check_json_object(checkpoint)), -- durable adapter state or reference
  --endregion adapter

  channel_chat_id         text        references channel_chat (id),
  channel_thread_id       text,
  context_id              text, -- optional logical binding to ai_context.id (no FK to keep agent/ independent of context/)
  role                    text, -- role within a Context, e.g. Primary, Steward, Ops, Cron, Chore, Reviewer, Worker

  --region include(fields, title, summary, description)
  title       text not null default '',
  summary     text,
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

  --region runtime
  presence                text        check (presence in ('Online', 'Expired', 'Offline')), -- null until observed
  presence_reason         text,
  last_seen_at            timestamptz, -- last runtime heartbeat
  runtime                 jsonb       not null default '{}'::jsonb, -- latest runtime snapshot
  runtime_revision        bigint      not null default 0,
  capabilities            text[]      not null default '{}', -- capabilities declared by the adapter or reported by the runtime
  --endregion runtime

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
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  check (runtime_mode <> 'External' or runtime_scope is not null),
  check (runtime_scope is null or agent_type is not null),
  check (runtime_session_id is null or runtime_scope is not null),
  unique (user_id, agent_type, runtime_scope, runtime_session_id)
);

create index if not exists ai_agent_session_context_idx
  on ai_agent_session (context_id, updated_at desc) where context_id is not null and deleted_at is null;
