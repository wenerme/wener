-- Archived WeChat account identity (anchor for contacts, conversations, messages, and media assets)
create table if not exists wechat_account
(
  --region include(id, prefix=wxacc, tid)
  id  text primary key default gen_type_id('wxacc'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wxid         text        not null, -- stable WeChat internal id (wxid_... or legacy handle)
  alias        text,                 -- user-chosen WeChat ID
  display_name text,
  avatar_url   text,
  phone        text,
  region       text,
  signature    text,

  --region include(state, Active, Offline, Disabled, Archived)
  state text not null default 'Active' check (state in ('Active', 'Offline', 'Disabled', 'Archived')),
  --endregion

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(import, sync)
  imported_at       timestamptz,
  synced_at         timestamptz,
  source_created_at timestamptz,
  source_updated_at timestamptz,
  source_deleted_at timestamptz,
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

  unique (tid, id)
);

create unique index if not exists wechat_account_wxid_active_key
  on wechat_account (tid, wxid)
  where deleted_at is null;
