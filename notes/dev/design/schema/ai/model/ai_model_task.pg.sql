-- Durable asynchronous model request with a retrievable client response.
create table if not exists ai_model_task
(
  --region include(id, prefix=aimt, tid, !tid_required)
  id  text primary key default gen_type_id('aimt'),
  uid uuid not null default gen_random_uuid() unique,
  tid text references tenant (id) on delete cascade,
  --endregion

  --region include(owner, required, generated)
  owner_type               text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text not null,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  --endregion

  --region task
  request_id     text not null,
  trace_id       text,
  parent_task_id text,
  origin_task_id text,
  --endregion task

  --region client
  api        text  not null,
  model_name text  not null,
  request    jsonb not null check (check_json_object(request)), -- API body, without transport credentials
  response   jsonb check (check_json_object(response)), -- latest client-facing response, including the terminal result
  --endregion client

  --region upstream
  upstream_provider_id text references ai_model_provider (id),
  upstream_api         text,
  upstream_model       text,
  upstream_task_id     text, -- retrievable provider resource ID, e.g. an OpenAI Responses ID
  upstream_status      text, -- provider-native status
  --endregion upstream

  --region execution
  --region include(status, Queued, Running, Completed, Incomplete, Failed, Cancelled)
  status text not null default 'Queued' check (status in ('Queued', 'Running', 'Completed', 'Incomplete', 'Failed', 'Cancelled')),
  --endregion
  started_at      timestamptz,
  completed_at    timestamptz,
  last_polled_at  timestamptz,
  next_poll_at    timestamptz,
  expires_at      timestamptz not null, -- local request and response retention deadline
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

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  check (upstream_task_id is null or upstream_provider_id is not null),
  check (next_poll_at is null or (upstream_task_id is not null and status in ('Queued', 'Running'))),
  check ((status in ('Completed', 'Incomplete', 'Failed', 'Cancelled')) = (completed_at is not null)),
  check (status <> 'Completed' or response is not null)
);

create unique index if not exists ai_model_task_upstream_key on ai_model_task (upstream_provider_id, upstream_task_id) where upstream_task_id is not null;
create index if not exists ai_model_task_next_poll_idx on ai_model_task (next_poll_at, id) where next_poll_at is not null and deleted_at is null;
create index if not exists ai_model_task_expires_idx on ai_model_task (expires_at);
