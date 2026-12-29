-- Telegram peer / contact record observed by an account (User, Bot, or Channel-as-sender)
create table if not exists telegram_contact
(
  --region include(id, prefix=tgcon, tid)
  id  text primary key default gen_type_id('tgcon'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_account_id text        not null,
  peer_id             bigint      not null, -- canonical Telegram user/bot ID
  access_hash         bigint,               -- MTProto account-scoped access_hash
  username            text,
  first_name          text,
  last_name           text,
  display_name        text,
  phone               text,
  is_bot              boolean     not null default false,
  is_verified         boolean     not null default false,
  is_premium          boolean     not null default false,

  --region include(state, Active, Deleted, Blocked, Unknown)
  state text not null default 'Active' check (state in ('Active', 'Deleted', 'Blocked', 'Unknown')),
  --endregion

  --region include(fields, revision, metadata, raw)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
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

  unique (tid, id),
  unique (tid, telegram_account_id, id),
  foreign key (tid, telegram_account_id) references telegram_account (tid, id) on delete cascade
);

create unique index if not exists telegram_contact_peer_active_key
  on telegram_contact (tid, telegram_account_id, peer_id)
  where deleted_at is null;
