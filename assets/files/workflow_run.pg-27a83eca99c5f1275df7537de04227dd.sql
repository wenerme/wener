-- Business execution and result; the durable engine owns timers and execution history.
create table if not exists workflow_run
(
  --region include(id, prefix=wfrun, tid)
  id  text primary key default gen_type_id('wfrun'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region invocation
  workflow_id               text not null,
  workflow_revision_id      text not null,
  run_as_type               text not null check (run_as_type in ('User', 'ServiceAccount')),
  run_as_id                 text not null,
  run_as_user_id            text generated always as (case when run_as_type = 'User' then run_as_id end) stored references users (id),
  run_as_service_account_id text generated always as (case when run_as_type = 'ServiceAccount' then run_as_id end) stored references service_account (id),
  trigger_type              text not null default 'Manual' check (trigger_type in ('Manual', 'Api', 'Schedule', 'Event', 'Internal')),
  trigger_id                text,
  trace_id                  text,
  --region include(idempotency, required)
  idempotency_key text not null,
  --endregion
  request_sha256            text not null check (request_sha256 collate "C" ~ '^[0-9a-f]{64}$'),
  input                     jsonb not null,
  --endregion invocation

  --region engine
  engine_key       text not null, -- stable runtime namespace, not just the engine type
  engine_run_id    text,
  engine_status    text, -- native runtime status
  engine_synced_at timestamptz,
  --endregion engine

  --region execution
  --region include(status, Queued, Running, Waiting, Completed, Failed, Cancelled, Unknown)
  status text not null default 'Queued' check (status in ('Queued', 'Running', 'Waiting', 'Completed', 'Failed', 'Cancelled', 'Unknown')),
  --endregion
  started_at          timestamptz,
  completed_at        timestamptz,
  cancel_requested_at timestamptz,
  output              jsonb,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  --endregion execution

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  unique (tid, id),
  unique (tid, workflow_id, idempotency_key),
  foreign key (tid, workflow_id, workflow_revision_id) references workflow_revision (tid, workflow_id, id),
  check ((status in ('Completed', 'Failed', 'Cancelled')) = (completed_at is not null))
);

create unique index if not exists workflow_run_engine_key on workflow_run (engine_key, engine_run_id) where engine_run_id is not null;
create index if not exists workflow_run_history_idx on workflow_run (tid, workflow_id, created_at desc, id desc);
