-- Current business case. The stable key is independent of project membership.
create table if not exists cases
(
  --region include(id, prefix=case, tid, eid)
  id  text primary key default gen_type_id('case'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  --endregion

  project_id     text,
  parent_id      text,
  key            text not null check (btrim(key) <> ''),
  definition_key text,
  type           text not null check (btrim(type) <> ''),
  title          text not null check (btrim(title) <> ''),
  summary        text,
  description    text, -- current Markdown body, not the timeline
  priority       text not null default 'None' check (priority in ('None', 'Low', 'Medium', 'High', 'Urgent')),

  --region include(owner, required, generated)
  owner_type               text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text not null,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  --endregion

  --region follow-up
  reporter_id      text,
  assignee_id      text,
  next_action      text,
  waiting_on       text,
  review_at        timestamptz,
  start_when       text,
  exit_criteria    text,
  progress_at      timestamptz,
  progress_ref     text,
  opened_at        timestamptz not null default current_timestamp,
  last_activity_at timestamptz not null default current_timestamp,
  --endregion follow-up

  --region include(status, Open, Closed)
  status text not null default 'Open' check (status in ('Open', 'Closed')),
  --endregion
  close_reason  text check (close_reason in ('Completed', 'Duplicate', 'NotNeeded', 'Invalid', 'WontFix', 'Cancelled')),
  close_summary text check (btrim(close_summary) <> ''),
  evidence      text,
  closed_at     timestamptz,
  closed_by_id  text,

  attributes_schema_version text,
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

  unique (tid, id),
  unique (tid, key),
  unique (tid, eid),
  check ((definition_key is null) = (attributes_schema_version is null)),
  foreign key (tid, definition_key, type, attributes_schema_version)
    references case_definition (tid, key, type, version),
  foreign key (tid, project_id) references project (tid, id) on delete restrict,
  foreign key (tid, parent_id) references cases (tid, id),
  check (parent_id <> id),
  check (check_json_object(attributes)),
  check (revision > 0),
  check (closed_at >= opened_at),
  check ((status = 'Open' and num_nonnulls(close_reason, close_summary, closed_at, closed_by_id) = 0)
      or (status = 'Closed' and close_reason is not null and close_summary is not null and closed_at is not null))
);

create index if not exists cases_project_idx on cases (tid, project_id, status, last_activity_at desc)
  where deleted_at is null and project_id is not null;
create index if not exists cases_parent_idx on cases (tid, parent_id) where deleted_at is null and parent_id is not null;
create index if not exists cases_owner_idx on cases (tid, owner_id, status) where deleted_at is null;
create index if not exists cases_assignee_idx on cases (tid, assignee_id, status) where deleted_at is null and assignee_id is not null;
create index if not exists cases_review_idx on cases (tid, review_at, id)
  where deleted_at is null and status = 'Open' and review_at is not null;
