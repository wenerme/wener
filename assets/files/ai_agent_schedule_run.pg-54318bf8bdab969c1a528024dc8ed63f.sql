create table if not exists ai_agent_schedule_run
(
  --region include(id, prefix=aischr, !uid)
  id text primary key default gen_type_id('aischr'),
  --endregion

  schedule_id       text        not null references ai_agent_schedule (id) on delete cascade,
  schedule_revision bigint      not null,
  scheduled_for     timestamptz not null,
  request_id        text, -- runNow idempotency key
  --region include(status, Dispatched, Skipped, Blocked)
  status text not null default 'Dispatched' check (status in ('Dispatched', 'Skipped', 'Blocked')),
  --endregion
  reason            text,
  run_id            text        references ai_agent_run (id),

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
