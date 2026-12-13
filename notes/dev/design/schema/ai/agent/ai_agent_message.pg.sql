create table if not exists ai_agent_message
(
  --region include(id, prefix=aiam)
  id  text primary key default gen_type_id('aiam'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  session_id        text        not null references ai_agent_session (id),
  run_id            text        references ai_agent_run (id),
  input_id          text, -- consumed session inbox input, not a queue flag
  parent_message_id text        references ai_agent_message (id),
  sequence          bigint      not null,
  run_sequence      bigint,

  last_assistant_message_id text references ai_agent_message (id) on delete set null, -- optional turn preview on the user message

  ingest_actor_id   text        check (btrim(ingest_actor_id) <> ''), -- authorized history writer assigned by the service
  --region include(idempotency)
  idempotency_key text,
  --endregion

  role              text        not null check (role in ('system', 'developer', 'user', 'assistant', 'tool', 'function')),
  kind              text        not null default 'Message' check (kind in ('Message', 'Compact')),
  name              text,
  content           jsonb, -- inline body when not stored as message parts

  --region include(status, Pending, Streaming, Completed, Failed, Cancelled)
  status text not null default 'Pending' check (status in ('Pending', 'Streaming', 'Completed', 'Failed', 'Cancelled')),
  --endregion
  trace_id          text,
  error_code        text,
  error_message     text,
  completed_at      timestamptz,

  provider_metadata jsonb       not null default '{}'::jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (session_id, sequence),
  unique (session_id, run_id, run_sequence),
  foreign key (session_id, run_id, input_id) references ai_agent_input (session_id, run_id, id) on delete set null (input_id),
  check (input_id is null or (run_id is not null and role = 'user')),
  check (last_assistant_message_id is null or (role = 'user' and kind = 'Message' and last_assistant_message_id <> id)),
  check ((ingest_actor_id is null) = (idempotency_key is null)),
  check (btrim(idempotency_key) <> '')
);

create unique index if not exists ai_agent_message_ingest_key_idx
  on ai_agent_message (session_id, ingest_actor_id, idempotency_key) where idempotency_key is not null;

create unique index if not exists ai_agent_message_input_idx
  on ai_agent_message (input_id) where input_id is not null;

create index if not exists ai_agent_message_last_assistant_idx
  on ai_agent_message (last_assistant_message_id) where last_assistant_message_id is not null;
