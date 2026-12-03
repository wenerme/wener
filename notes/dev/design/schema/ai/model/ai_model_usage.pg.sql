create table if not exists ai_model_usage
(
  --region include(id, prefix=aimu)
  id  text primary key default gen_type_id('aimu'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(user, !required, on_delete=restrict)
  user_id text references users (id) on delete restrict,
  --endregion
  access_token_id     text,
  actor_user_id       text            references users (id) on delete restrict,

  request_id          text            not null,
  client_request_id   text,
  upstream_request_id text,
  session_id          text,
  session_source      text,
  user_agent          text,

  provider_name       text,
  model_name          text            not null,
  upstream_model_name text            not null,
  response_model      text,
  api                 text            not null,
  status_code         smallint,
  finish_reason       text,

  cost_amount         numeric(24, 12),
  cost_currency       text,
  price_id            text,

  error_code          text,
  error_type          text,
  error_message       text,

  e2e_latency_ms      bigint          not null default 0,
  ttft_ms             bigint,
  tpot_ms             bigint,

  input_tokens        bigint          not null default 0,
  output_tokens       bigint          not null default 0,
  reasoning_tokens    bigint          not null default 0,
  image_tokens        bigint          not null default 0,
  cache_read_tokens   bigint          not null default 0,
  cache_write_tokens  bigint          not null default 0,
  total_tokens        bigint          not null default 0,

  upstream_usage      jsonb           not null default '{}'::jsonb,
  request_detail      jsonb,
  response_detail     jsonb,
  request_digest      jsonb,
  response_digest     jsonb,
  flags               text[]          not null default '{}',

  agent_session_id    text,
  agent_run_id        text,
  agent_call_id       text,
  agent_call_kind     text            check (agent_call_kind in ('Model', 'Compaction')),

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp
  --endregion
);
