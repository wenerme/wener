-- Durable session inbox; only consumed inputs can appear in the conversation history.
create table if not exists ai_agent_input
(
  --region include(id, prefix=aiain)
  id  text primary key default gen_type_id('aiain'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  session_id    text not null references ai_agent_session (id),
  submitter_id  text not null check (btrim(submitter_id) <> ''), -- trusted, stable principal namespace
  source_type   text check (btrim(source_type) <> ''),
  source_id     text check (btrim(source_id) <> ''), -- e.g. event_subscription_delivery.id
  --region include(idempotency, required)
  idempotency_key text not null,
  --endregion
  request_sha256 text  not null check (request_sha256 collate "C" ~ '^[0-9a-f]{64}$'), -- original submission fingerprint, unchanged by edits
  content        jsonb not null check (jsonb_typeof(content) in ('string', 'array', 'object')), -- current input body or immutable reference
  trace_id       text,

  delivery      text not null default 'FollowUp' check (delivery in ('FollowUp', 'Steer', 'Prompt')),
  target_run_id text, -- required only for Steer
  run_id        text, -- run which consumed the input
  command_id    text unique, -- Send command for an external runtime, if needed

  --region include(status, Queued, Forwarding, Consumed, Skipped, Failed, Cancelled, Expired, reason)
  status        text not null default 'Queued' check (status in ('Queued', 'Forwarding', 'Consumed', 'Skipped', 'Failed', 'Cancelled', 'Expired')),
  status_reason text,
  --endregion
  available_at  timestamptz not null default current_timestamp,
  expires_at    timestamptz,
  completed_at  timestamptz, -- input settlement, not run completion

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (session_id, submitter_id, idempotency_key),
  unique (session_id, run_id, id),
  foreign key (session_id, target_run_id) references ai_agent_run (session_id, id),
  foreign key (session_id, run_id) references ai_agent_run (session_id, id),
  foreign key (session_id, command_id) references ai_agent_command (session_id, id),
  check ((source_type is null) = (source_id is null)),
  check (btrim(idempotency_key) <> ''),
  check ((delivery = 'Steer') = (target_run_id is not null)),
  check (target_run_id is null or run_id is null or run_id = target_run_id),
  check (status <> 'Queued' or command_id is null),
  check (status <> 'Forwarding' or command_id is not null),
  check ((status = 'Consumed') = (run_id is not null)),
  check ((status in ('Consumed', 'Skipped', 'Failed', 'Cancelled', 'Expired')) = (completed_at is not null))
);

create unique index if not exists ai_agent_input_subscription_delivery_key
  on ai_agent_input (source_id) where source_type = 'EventSubscriptionDelivery';

create index if not exists ai_agent_input_session_queue_idx
  on ai_agent_input (session_id, available_at, id) where status = 'Queued';
