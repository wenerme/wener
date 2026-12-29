-- Per-account synchronization cursor separating Bot API update_offset from MTProto pts/qts/seq
create table if not exists telegram_sync_state
(
  --region include(id, prefix=tgsync, tid)
  id  text primary key default gen_type_id('tgsync'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_account_id text        not null,
  update_offset       bigint,               -- Bot API getUpdates offset
  pts                 bigint,               -- MTProto common message box pts
  qts                 bigint,               -- MTProto secret/secondary qts
  seq                 bigint,               -- MTProto state seq
  state_date          timestamptz,          -- MTProto updates.state date
  cursor              jsonb       not null default '{}'::jsonb, -- extensible per-collector cursor
  last_synced_at      timestamptz,

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, telegram_account_id),
  foreign key (tid, telegram_account_id) references telegram_account (tid, id) on delete cascade
);
