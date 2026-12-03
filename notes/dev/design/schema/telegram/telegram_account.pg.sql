-- Telegram account / bot / collector identity (supports Bot API, MTProto userbot, TDLib, and offline Export)
create table if not exists telegram_account
(
  --region include(id, prefix=tgacc, tid)
  id  text primary key default gen_type_id('tgacc'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  account_key  text        not null, -- stable tenant-scoped key (e.g. bot:<id>, user:<id>, export:<name>)
  source_kind  text        not null default 'Mtproto' check (source_kind in ('BotApi', 'Mtproto', 'Tdlib', 'Export')),
  telegram_id  bigint,               -- numeric Telegram user/bot ID
  username     text,
  display_name text,
  phone        text,
  is_bot       boolean     not null default false,
  capabilities jsonb       not null default '{}'::jsonb,

  --region include(state, Active, Disabled, Archived)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  unique (tid, id),
  unique (tid, account_key)
);
