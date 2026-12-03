-- Append-only audit events; intentionally omits FK to users to preserve history after user deletion
create table if not exists audit_event
(
  --region include(id, prefix=aevt)
  id  text primary key default gen_type_id('aevt'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  occurred_at           timestamptz not null default current_timestamp,
  category              text        not null check (category in ('Authentication', 'Session', 'Account', 'Resource', 'Service')),
  action                text        not null,
  result                text        not null check (result in ('Success', 'Error', 'Rejected', 'Cancelled')),
  severity              text        not null default 'Info' check (severity in ('Info', 'Notice', 'Warning', 'Error', 'Critical')),
  status                integer,
  code                  text,

  service               text,
  method                text,
  route                 text,
  entity_type           text,
  entity_id             text,
  entity_sensitivity    text        check (entity_sensitivity in ('Public', 'Internal', 'Confidential', 'Restricted')),

  client_ip             text,
  user_agent            text,
  request_id            text,
  trace_id              text,
  authentication_method text,
  session_id            text,
  credential_id         text,
  credential_scopes     text[],
  duration_ms           bigint,

  user_id               text,
  actor_user_id         text,
  impersonated          boolean     not null default false,

  request               jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb
  --endregion
);
