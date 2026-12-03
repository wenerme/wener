-- Append-only non-telemetry fact stream emitted by or observed for a device (data plane)
create table if not exists device_event
(
  --region include(id, prefix=devevt)
  id  text primary key default gen_type_id('devevt'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  device_id         text        not null references device (id),
  command_id        text,
  type              text        not null, -- e.g. Booted, Connected, Disconnected, CommandAck, CommandResult, Alert
  source            text        not null, -- e.g. Device, Gateway, ControlPlane
  source_session_id text,
  sequence          bigint      check (sequence is null or sequence >= 0),
  source_event_id   text,
  occurred_at       timestamptz not null default current_timestamp,
  received_at       timestamptz not null default current_timestamp,
  payload           jsonb       not null default '{}'::jsonb,

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  foreign key (device_id, command_id) references device_command (device_id, id),
  check ((source_session_id is null) = (sequence is null)),
  check (source_event_id is not null or source_session_id is not null)
);

create unique index if not exists device_event_source_sequence_key
  on device_event (device_id, source, source_session_id, sequence)
  where source_session_id is not null;

create unique index if not exists device_event_source_event_key
  on device_event (device_id, source, source_event_id)
  where source_event_id is not null;
