-- Recurring or one-time trigger for a configured task.
create table if not exists task_schedule
(
  --region include(id, prefix=tasksch, tid)
  id  text primary key default gen_type_id('tasksch'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  task_id                   text  not null,
  task_revision             bigint not null check (task_revision > 0), -- definition revision approved for delegated execution
  run_as_service_account_id text  not null references service_account (id),
  input                     jsonb not null default '{}'::jsonb check (check_json_object(input)), -- overrides task defaults
  --region include(fields, title)
  title text not null default '',
  --endregion

  --region timing
  kind                  text        not null check (kind in ('Once', 'Interval', 'Cron', 'RRule')),
  run_at                timestamptz,
  interval_seconds      integer     check (interval_seconds > 0),
  anchor_at             timestamptz, -- fixed interval anchor or RRULE DTSTART
  cron                  text        check (btrim(cron) <> ''),
  rrule                 text        check (btrim(rrule) <> ''), -- RFC 5545 recurrence rule
  timezone              text        not null default 'UTC' check (check_timezone(timezone)),
  misfire_policy        text        not null default 'Skip' check (misfire_policy in ('Skip', 'RunOnce')),
  misfire_grace_seconds integer     not null default 120 check (misfire_grace_seconds >= 0),
  next_run_at           timestamptz,
  --endregion timing

  --region include(state, Active, Paused, Completed, Archived)
  state text not null default 'Active' check (state in ('Active', 'Paused', 'Completed', 'Archived')),
  --endregion

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  unique (tid, task_id, id),
  foreign key (tid, task_id) references task (tid, id),
  check ((kind = 'Once') = (run_at is not null)),
  check ((kind = 'Interval') = (interval_seconds is not null)),
  check ((kind in ('Interval', 'RRule')) = (anchor_at is not null)),
  check ((kind = 'Cron') = (cron is not null)),
  check ((kind = 'RRule') = (rrule is not null)),
  check (state <> 'Active' or next_run_at is not null)
);

create index if not exists task_schedule_next_run_idx on task_schedule (tid, next_run_at, id) where state = 'Active' and deleted_at is null;
