-- 1:1 runtime & presence state for external agent instances (isolates frequent heartbeats from ai_agent_session)
create table if not exists ai_agent_session_state
(
  --region include(id, prefix=aiass)
  id  text primary key default gen_type_id('aiass'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion
  session_id       text        not null unique references ai_agent_session (id) on delete cascade,

  presence         text        not null default 'Online' check (presence in ('Online', 'Expired', 'Offline')),
  presence_reason  text,

  runtime          jsonb       not null default '{}'::jsonb,
  runtime_revision bigint      not null default 0,
  capabilities     text[]      not null default '{}',
  last_seen_at     timestamptz not null default current_timestamp,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
