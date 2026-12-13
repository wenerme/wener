-- Single prompt execution record & generation batch
create table if not exists ai_prompt_run
(
  --region include(id, prefix=aipr)
  id  text primary key default gen_type_id('aipr'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  template_id           text        not null references ai_prompt_template (id) on delete restrict,
  template_revision     bigint      not null,
  --region include(user, on_delete=restrict)
  user_id text not null references users (id) on delete restrict,
  --endregion
  template_snapshot     jsonb       not null,

  model                 text        not null,
  input                 jsonb       not null default '{}'::jsonb,
  options               jsonb       not null default '{}'::jsonb,
  --region include(status, Queued, Running, Completed, Failed, Cancelled)
  status text not null default 'Queued' check (status in ('Queued', 'Running', 'Completed', 'Failed', 'Cancelled')),
  --endregion

  usage                 jsonb       not null default '{}'::jsonb,
  output_message        text,
  output_images         jsonb       not null default '[]'::jsonb,
  output_files          jsonb       not null default '[]'::jsonb,

  trace_id              text,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  execution_id          uuid        unique,
  execution_deadline_at timestamptz,
  started_at            timestamptz,
  completed_at          timestamptz,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
