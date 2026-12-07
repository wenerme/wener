-- Hot operational audit log for security events and business operations (immutable compliance archive belongs to external cold sink; CRUD governed at service layer)
create table if not exists audit_log
(
  --region identity
  --region include(id, prefix=audlog)
  id  text primary key default gen_type_id('audlog'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion
  tid text, -- trusted tenant context; null for platform or unattributed events
  --endregion identity

  --region operation
  occurred_at timestamptz not null default statement_timestamp(),
  category    text        not null, -- e.g. Authentication, Resource, Http, Rpc, Query, Agent
  action      text        not null, -- normalized audit action (e.g. Login, Create, Update, Query, Invoke)
  service     text,       -- handling service, RPC service, or backend system (e.g. postgresql, cls)
  method      text,       -- protocol or call method (e.g. GET, POST, GetUser, SELECT, Search)
  operation   text,       -- route template, RPC operation, or domain operation name
  title       text,       -- optional human-readable title
  summary     text,       -- optional human-readable summary
  result      text        not null check (result in ('Success', 'Error', 'Rejected', 'Cancelled')),
  severity    text        not null default 'Info' check (severity in ('Info', 'Notice', 'Warning', 'Error', 'Critical')),
  status      text,       -- raw protocol, engine, or business status (e.g. 200, 403, PERMISSION_DENIED)
  code        text,       -- protocol, SQLSTATE, or business code (e.g. 200, 7, 42501)
  duration_ms bigint      check (duration_ms >= 0),
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  --endregion operation

  --region principal
  user_id               text, -- effective user and scope of personal audit queries
  actor_type            text, -- e.g. User, ServiceAccount, AgentSession
  actor_id              text, -- actual actor, independent of the effective user
  impersonated          boolean not null default false,
  authentication_method text,
  session_id            text, -- non-secret reference or digest
  credential_id         text, -- reference only
  credential_scopes     text[],
  --endregion principal

  --region target
  --region include(entity)
  entity_type text,
  entity_id   text,
  --endregion
  targets     text[], -- accessed or affected targets (e.g. tables, views, log topics, resource keys)
  --region include(fields, sensitivity)
  sensitivity text check (sensitivity in ('Public', 'Internal', 'Confidential', 'Restricted')),
  --endregion
  --endregion target

  --region request
  request_id       text,
  trace_id         text,
  client_ip        inet,
  user_agent       text,
  query            text,   -- redacted query text, SQL, or search expression
  request_summary  jsonb   check (check_json_object(request_summary)),
  response_summary jsonb   check (check_json_object(response_summary)),
  result_count     bigint  check (result_count >= 0),
  result_bytes     bigint  check (result_bytes >= 0),
  --endregion request

  --region change
  before jsonb check (check_json_object(before)), -- selected values before the change
  after  jsonb check (check_json_object(after)),  -- selected values after the change
  --endregion change

  --region include(fields, tags, metadata)
  tags     text[] not null default '{}',
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  check ((actor_type is null) = (actor_id is null)),
  check (not impersonated or (user_id is not null and actor_id is not null)),
  check (entity_id is null or entity_type is not null)
);

create index if not exists audit_log_timeline_idx on audit_log (tid, occurred_at desc, id desc);
create index if not exists audit_log_user_idx on audit_log (tid, user_id, occurred_at desc, id desc) where user_id is not null;
create index if not exists audit_log_actor_idx on audit_log (tid, actor_type, actor_id, occurred_at desc, id desc) where actor_id is not null;
create index if not exists audit_log_entity_idx on audit_log (tid, entity_id, occurred_at desc, id desc) where entity_id is not null;
create index if not exists audit_log_request_idx on audit_log (tid, request_id) where request_id is not null;
create index if not exists audit_log_trace_idx on audit_log (tid, trace_id) where trace_id is not null;
