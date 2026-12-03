-- Per-entity default discovery, read/use audience, and access-request policy
create table if not exists entity_access_control_policy
(
  --region include(id, prefix=eacp)
  id  text primary key default gen_type_id('eacp'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
  --endregion

  discover_audience      text   not null default 'None' check (discover_audience in ('None', 'Authenticated')),
  read_audience          text   not null default 'None' check (read_audience in ('None', 'Authenticated')),
  use_audience           text   not null default 'None' check (use_audience in ('None', 'Authenticated')),
  request_audience       text   not null default 'None' check (request_audience in ('None', 'Authenticated')),
  requestable_actions    text[] not null default '{}',
  max_grant_duration_sec int    check (max_grant_duration_sec is null or max_grant_duration_sec > 0),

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

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  unique (entity_type, entity_id),
  check (request_audience = 'None' or discover_audience = 'Authenticated')
);
