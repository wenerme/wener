-- Firmware / agent release package catalog for OTA updates (IoT firmware or desktop agent builds)
create table if not exists device_firmware
(
  --region include(id, prefix=devfw)
  id  text primary key default gen_type_id('devfw'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  firmware_id text not null unique,
  device_type text not null,
  version     text not null,
  build       text,

  --region include(state, Active, Archived)
  state text not null default 'Active' check (state in ('Active', 'Archived')),
  --endregion

  --region payload
  data        jsonb not null default '{}'::jsonb, -- release artifact URI, checksum, rollout rules
  config      jsonb not null default '{}'::jsonb,
  snapshot    jsonb not null default '{}'::jsonb,
  --endregion payload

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

  check (deleted_at is null or state = 'Archived')
);
