-- Append-only high-frequency health / telemetry sample reported by a device (separate from low-frequency device_event)
create table if not exists device_telemetry_sample
(
  --region include(id, prefix=devtel)
  id  text primary key default gen_type_id('devtel'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  device_id            text        not null references device (id),
  boot_id              text        not null,
  boot_generation      bigint      not null check (boot_generation >= 0),
  request_id           bigint      not null check (request_id > 0),
  occurred_at          timestamptz not null default current_timestamp,
  received_at          timestamptz not null default current_timestamp,
  uptime_ms            bigint      not null check (uptime_ms >= 0),
  free_heap_bytes      bigint      check (free_heap_bytes is null or free_heap_bytes >= 0),
  min_free_heap_bytes  bigint      check (min_free_heap_bytes is null or min_free_heap_bytes >= 0),
  max_free_block_bytes bigint      check (max_free_block_bytes is null or max_free_block_bytes >= 0),
  reset_reason         int,
  metrics              jsonb       not null default '{}'::jsonb, -- generic CPU/mem/disk/sensor measurements
  states               jsonb       not null default '[]'::jsonb,
  context              jsonb       not null default '{}'::jsonb, -- firmware, board/OS, module context (no credentials)

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (device_id, boot_generation, request_id)
);
