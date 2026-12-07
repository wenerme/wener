create table if not exists ai_agent_message_part
(
  --region include(id, prefix=aiamp)
  id  text primary key default gen_type_id('aiamp'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  session_id        text        not null references ai_agent_session (id),
  run_id            text        references ai_agent_run (id),
  message_id        text        not null references ai_agent_message (id) on delete cascade,
  sequence          bigint      not null,

  type              text        not null, -- text, reasoning, file, source-*, tool-*, data-*
  text              text,
  tool_call_id      text,
  tool_name         text,
  tool_input        jsonb,
  tool_output       jsonb,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  media_type        text,
  filename          text,
  url               text,

  state             text,
  completed_at      timestamptz,

  payload           jsonb       not null default '{}'::jsonb,
  provider_metadata jsonb       not null default '{}'::jsonb,

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (message_id, sequence)
);
