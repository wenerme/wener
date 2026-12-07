-- One logical execution; automatic attempts share the run ID.
create table if not exists task_run
(
  --region include(id, prefix=taskrun, tid)
  id  text primary key default gen_type_id('taskrun'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region definition
  task_id       text   not null,
  task_revision bigint not null check (task_revision > 0),
  handler       text   not null check (check_key(handler)),
  task_snapshot jsonb  not null default '{}'::jsonb check (check_json_object(task_snapshot)),
  --endregion definition

  --region trigger
  trigger_type      text        not null default 'Manual' check (trigger_type in ('Manual', 'Schedule', 'Event', 'Internal')),
  schedule_id       text,
  schedule_revision bigint      check (schedule_revision > 0),
  scheduled_for     timestamptz, -- nominal schedule occurrence, distinct from available_at
  run_as_type       text        not null check (run_as_type in ('User', 'ServiceAccount')),
  run_as_id         text        not null,
  trace_id          text,
  --region include(idempotency)
  idempotency_key text,
  --endregion
  --endregion trigger

  --region queue
  --region include(status, Queued, Running, Completed, Failed, Cancelled)
  status text not null default 'Queued' check (status in ('Queued', 'Running', 'Completed', 'Failed', 'Cancelled')),
  --endregion
  priority            integer     not null default 0,
  available_at        timestamptz not null default current_timestamp,
  attempt_count       integer     not null default 0 check (attempt_count >= 0),
  max_attempts        integer     not null check (max_attempts > 0),
  lease_owner         text,
  lease_token         uuid,
  lease_expires_at    timestamptz,
  cancel_requested_at timestamptz,
  started_at          timestamptz,
  completed_at        timestamptz,
  --endregion queue

  --region payload
  input  jsonb not null default '{}'::jsonb check (check_json_object(input)),
  output jsonb,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  --endregion payload

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  foreign key (tid, task_id) references task (tid, id),
  foreign key (tid, task_id, schedule_id) references task_schedule (tid, task_id, id),
  check ((trigger_type = 'Schedule') = (schedule_id is not null)),
  check ((schedule_id is null) = (schedule_revision is null)),
  check ((schedule_id is null) = (scheduled_for is null)),
  check (trigger_type <> 'Schedule' or run_as_type = 'ServiceAccount'),
  check (attempt_count <= max_attempts),
  check ((status = 'Running') = (lease_token is not null)),
  check ((lease_token is null) = (lease_owner is null)),
  check ((lease_token is null) = (lease_expires_at is null)),
  check ((status in ('Completed', 'Failed', 'Cancelled')) = (completed_at is not null))
);

create unique index if not exists task_run_schedule_occurrence_key on task_run (tid, schedule_id, scheduled_for) where schedule_id is not null;
create unique index if not exists task_run_idempotency_key on task_run (tid, task_id, idempotency_key) where idempotency_key is not null;
create index if not exists task_run_queue_idx on task_run (tid, handler, priority desc, available_at, id) where status = 'Queued';
create index if not exists task_run_lease_idx on task_run (tid, lease_expires_at, id) where status = 'Running';
create index if not exists task_run_history_idx on task_run (tid, task_id, created_at desc, id desc);
