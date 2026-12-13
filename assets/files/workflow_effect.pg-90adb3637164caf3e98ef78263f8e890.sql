-- Durable intent and receipt for one workflow capability call.
create table if not exists workflow_effect
(
  --region include(id, prefix=wfeff, tid)
  id  text primary key default gen_type_id('wfeff'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region intent
  run_id             text    not null,
  slot_key           text    not null, -- stable call position within the run across replays
  capability         text    not null,
  capability_version text    not null,
  idempotent         boolean not null default false, -- resolved adapter guarantee, not a caller assertion
  input              jsonb   not null,
  input_sha256       text    not null check (input_sha256 collate "C" ~ '^[0-9a-f]{64}$'),
  --region include(idempotency, required, unique)
  idempotency_key text not null unique,
  --endregion
  --endregion intent

  --region execution
  --region include(status, Pending, Running, Succeeded, Failed, Unknown)
  status text not null default 'Pending' check (status in ('Pending', 'Running', 'Succeeded', 'Failed', 'Unknown')),
  --endregion
  attempt_count   integer not null default 0 check (attempt_count >= 0),
  last_attempt_at timestamptz,
  receipt         jsonb,
  completed_at    timestamptz,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  --endregion execution

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, run_id, slot_key),
  foreign key (tid, run_id) references workflow_run (tid, id),
  check ((status in ('Succeeded', 'Failed')) = (completed_at is not null)),
  check (status <> 'Succeeded' or receipt is not null)
);
