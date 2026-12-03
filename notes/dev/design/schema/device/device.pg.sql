-- Unified device registry covering IoT hardware and managed OS hosts (durable identity & desired config; observed runtime lives in 1:1 device_state)
create table if not exists device
(
  --region include(id, prefix=dev)
  id  text primary key default gen_type_id('dev'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region identity
  device_id           text        not null unique, -- stable external hardware / install identity
  device_type         text        not null,        -- e.g. Esp32, LinuxHost, MacosHost, WindowsHost, Gateway
  platform            text,                        -- e.g. FreeRtos, Linux, Macos, Windows, Android, Ios
  os_version          text,
  arch                text,                        -- e.g. arm64, x86_64, xtensa, riscv32
  hostname            text,
  display_name        text,
  owner_user_id       text        references users (id) on delete set null,
  association_epoch   bigint      not null default 0 check (association_epoch >= 0), -- increments on rebind/reset to fence stale commands
  desired_firmware_id text        references device_firmware (id) on delete set null,
  --endregion identity

  --region include(state, Active, Disabled, Archived)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

  --region desired
  data                jsonb       not null default '{}'::jsonb, -- product-specific domain metadata
  config              jsonb       not null default '{}'::jsonb, -- desired configuration (desired shadow)
  --endregion desired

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
