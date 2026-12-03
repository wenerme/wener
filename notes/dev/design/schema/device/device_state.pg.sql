-- 1:1 runtime state & observed shadow snapshot for a device (isolates frequent heartbeats and reports from durable device config)
create table if not exists device_state
(
  --region include(id, prefix=devst)
  id  text primary key default gen_type_id('devst'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  device_id          text        not null unique references device (id) on delete cascade,

  --region connection
  --region include(status, Active, Idle, Offline, Degraded, Error, default=Offline)
  status text not null default 'Offline' check (status in ('Active', 'Idle', 'Offline', 'Degraded', 'Error')),
  --endregion
  boot_id            text,
  booted_at          timestamptz,
  last_connected_at  timestamptz,
  last_seen_at       timestamptz,
  last_reported_at   timestamptz,
  last_error_at      timestamptz,
  last_error_code    text,
  last_error_message text,
  --endregion connection

  --region snapshot
  reported           jsonb       not null default '{}'::jsonb, -- latest device-reported state (reported shadow)
  snapshot           jsonb       not null default '{}'::jsonb, -- server-frozen state projection
  capabilities       jsonb       not null default '{}'::jsonb, -- observed device / host capabilities
  --endregion snapshot

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  check ((boot_id is null) = (booted_at is null))
);
