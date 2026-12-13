create table if not exists ai_agent_run
(
  --region include(id, prefix=aiar)
  id  text primary key default gen_type_id('aiar'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  session_id          text        not null references ai_agent_session (id),
  parent_run_id       text        references ai_agent_run (id),
  retry_of_run_id     text        references ai_agent_run (id),

  actor_user_id       text        references users (id) on delete restrict,
  channel_message_id  text        references channel_message (id),
  schedule_run_id     text, -- references ai_agent_schedule_run (id); avoids cyclic DDL dependency with ai_agent_schedule_run.run_id

  initiator_kind      text        not null default 'Internal' check (initiator_kind in ('User', 'Channel', 'Assistant', 'Schedule', 'Internal')),
  initiator_user_id   text,
  runtime_type        text,
  runtime_run_id      text        unique,

  trigger_type        text        not null default 'Message' check (trigger_type in ('Message', 'Regenerate', 'Continue', 'Scheduled', 'System')),
  --region include(status, Queued, Running, Waiting, Completed, Failed, Cancelled)
  status text not null default 'Queued' check (status in ('Queued', 'Running', 'Waiting', 'Completed', 'Failed', 'Cancelled')),
  --endregion

  input               jsonb       not null default '{}'::jsonb,
  output              jsonb       not null default '{}'::jsonb,
  usage               jsonb       not null default '{}'::jsonb,

  total_tokens        bigint      not null default 0,
  input_tokens        bigint      not null default 0,
  output_tokens       bigint      not null default 0,
  reasoning_tokens    bigint      not null default 0,
  cached_input_tokens bigint      not null default 0,
  cached_write_tokens bigint      not null default 0,

  trace_id            text,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  cancel_requested_by text,
  cancel_requested_at timestamptz,
  started_at          timestamptz,
  completed_at        timestamptz,
  last_suspended_at   timestamptz,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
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

  unique (session_id, id)
);
