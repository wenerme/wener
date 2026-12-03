-- Live connection / installed agent runtime instance attached to a managed device (especially Windows/macOS/Linux hosts)
create table if not exists device_instance
(
  --region include(id, prefix=devins)
  id  text primary key default gen_type_id('devins'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  device_id         text        not null references device (id) on delete cascade,
  install_id        text        not null unique, -- persistent per-installation identifier
  connection_id     text,                        -- active transport/gateway connection identifier
  local_session_id  text,                        -- OS user session / process instance identifier
  process_id        bigint,
  app_version       text,

  --region state
  --region include(state, Active, Disabled, Retired)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Retired')),
  --endregion
  connection_state  text        not null default 'Offline' check (connection_state in ('Unknown', 'Connecting', 'Online', 'Degraded', 'Offline')),
  operating_state   text        not null default 'Active' check (operating_state in ('Active', 'Paused', 'Disabled')),
  capability_state  text        not null default 'Unknown' check (capability_state in ('Unknown', 'Ready', 'Stale', 'Error')),
  --endregion state

  --region heartbeat
  heartbeat_seq     bigint      not null default 0 check (heartbeat_seq >= 0),
  last_connected_at timestamptz,
  last_heartbeat_at timestamptz,
  capabilities      jsonb       not null default '{}'::jsonb,
  diagnostics       jsonb       not null default '{}'::jsonb,
  --endregion heartbeat

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb
  --endregion
);

create unique index if not exists device_instance_connection_key
  on device_instance (connection_id)
  where connection_id is not null and deleted_at is null;
