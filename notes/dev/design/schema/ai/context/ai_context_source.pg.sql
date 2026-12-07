-- Binds an ai_context to an upstream source (Channel, AgentSession, Workspace, Entity) and its event_subscription
create table if not exists ai_context_source
(
  --region include(id, prefix=aicxs, tid)
  id  text primary key default gen_type_id('aicxs'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  context_id       text not null,

  --region source
  source_type      text not null check (source_type in ('Channel', 'AgentSession', 'Workspace', 'Entity')),
  source_id        text not null,
  channel_id       text generated always as (case when source_type = 'Channel' then source_id end) stored references channel (id) on delete cascade,
  agent_session_id text generated always as (case when source_type = 'AgentSession' then source_id end) stored references ai_agent_session (id) on delete cascade,
  subscription_id  text, -- links to event_subscription routing upstream events into this context
  --endregion source

  --region include(fields, title)
  title text not null default '',
  --endregion

  --region policy
  ingest_mode     text  not null default 'Triage' check (ingest_mode in ('Observe', 'Triage', 'SyncOnly')),
  outbound_policy text  not null default 'Disabled' check (outbound_policy in ('Disabled', 'ApproveRequired', 'Auto')),
  filter_policy   jsonb not null default '{}'::jsonb check (check_json_object(filter_policy)), -- source-specific scope & noise filters (e.g. bot filtering, ownership scope)
  --endregion policy

  --region checkpoint
  cursor           jsonb       not null default '{}'::jsonb check (check_json_object(cursor)), -- context-side backfill/consumption watermark
  last_ingested_at timestamptz,
  --endregion checkpoint

  --region include(state, Active, Paused, Archived)
  state text not null default 'Active' check (state in ('Active', 'Paused', 'Archived')),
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

  foreign key (tid, context_id) references ai_context (tid, id) on delete cascade,
  foreign key (tid, subscription_id) references event_subscription (tid, id) on delete set null (subscription_id),
  unique (tid, context_id, id)
);

create unique index if not exists ai_context_source_unique_active
  on ai_context_source (tid, context_id, source_type, source_id) where deleted_at is null;

create index if not exists ai_context_source_subscription_idx
  on ai_context_source (tid, subscription_id) where subscription_id is not null and deleted_at is null;
