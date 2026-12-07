-- Scheduled prompt delivery for an AI agent session (Cron / RRule / Interval / Once; channel-agnostic)
create table if not exists ai_agent_schedule
(
  --region include(id, prefix=aisch)
  id  text primary key default gen_type_id('aisch'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(fields, title, description)
  title       text not null default '',
  description text,
  --endregion

  --region target
  --region include(owner, required)
  owner_type text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text not null,
  --endregion
  run_as_user_id        text        not null references users (id) on delete restrict,
  session_id            text        not null references ai_agent_session (id) on delete cascade,
  --endregion target

  --region schedule
  kind                  text        not null check (kind in ('Once', 'Interval', 'Cron', 'RRule')),
  run_at                timestamptz,
  interval_seconds      integer     check (interval_seconds is null or interval_seconds > 0),
  anchor_at             timestamptz, -- interval anchor or RRULE DTSTART
  cron                  text,
  rrule                 text,        -- RFC 5545 RRULE expression
  exdates               timestamptz[] not null default '{}',
  timezone              text        not null default 'Asia/Shanghai',
  misfire_policy        text        not null default 'Skip' check (misfire_policy in ('Skip', 'RunOnce')),
  misfire_grace_seconds integer     not null default 120 check (misfire_grace_seconds >= 0),
  --endregion schedule

  --region prompt
  prompt                text        not null,
  input                 jsonb       not null default '{}'::jsonb,
  delivery              text        not null default 'FollowUp' check (delivery in ('FollowUp', 'Steer', 'Prompt')),
  --endregion prompt

  --region runtime
  --region include(state, Active, Paused, Completed, Archived)
  state text not null default 'Active' check (state in ('Active', 'Paused', 'Completed', 'Archived')),
  --endregion
  next_run_at           timestamptz,
  last_run_at           timestamptz,
  last_schedule_run_id  text,
  last_run_id           text,
  run_count             integer     not null default 0 check (run_count >= 0),
  max_runs              integer     check (max_runs is null or max_runs > 0),
  --endregion runtime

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

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  check (
    (kind = 'Once' and run_at is not null)
      or (kind = 'Interval' and interval_seconds is not null)
      or (kind = 'Cron' and cron is not null)
      or (kind = 'RRule' and rrule is not null)
  )
);
