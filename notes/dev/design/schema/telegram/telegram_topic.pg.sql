-- Forum topic within a Telegram Forum-enabled supergroup (message_thread_id / top_msg_id)
create table if not exists telegram_topic
(
  --region include(id, prefix=tgtop, tid)
  id  text primary key default gen_type_id('tgtop'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_chat_id text        not null,
  topic_id         bigint      not null, -- Telegram message_thread_id / top_msg_id
  --region include(fields, title)
  title text not null default '',
  --endregion
  icon_color       int,
  icon_emoji_id    bigint,
  is_general       boolean     not null default false,
  is_closed        boolean     not null default false,
  is_hidden        boolean     not null default false,
  last_message_id  bigint,
  last_message_at  timestamptz,

  --region include(state, Active, Closed, Archived, Deleted)
  state text not null default 'Active' check (state in ('Active', 'Closed', 'Archived', 'Deleted')),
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

  unique (tid, id),
  unique (tid, telegram_chat_id, id),
  foreign key (tid, telegram_chat_id) references telegram_chat (tid, id) on delete cascade
);

create unique index if not exists telegram_topic_active_key
  on telegram_topic (tid, telegram_chat_id, topic_id)
  where deleted_at is null;
