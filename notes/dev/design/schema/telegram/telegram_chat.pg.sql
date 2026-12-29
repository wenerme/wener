-- Telegram chat / conversation observed by an account (Private, Group, Supergroup, Channel, Forum)
create table if not exists telegram_chat
(
  --region include(id, prefix=tgchat, tid)
  id  text primary key default gen_type_id('tgchat'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_account_id text        not null,
  peer_id             bigint      not null, -- canonical Telegram chat/channel ID (e.g. Bot API -100... or MTProto peer_id)
  access_hash         bigint,               -- MTProto account-scoped access_hash for channels/supergroups
  chat_type           text        not null default 'Unknown' check (chat_type in ('Private', 'Group', 'Supergroup', 'Channel', 'Unknown')),
  --region include(fields, title)
  title text not null default '',
  --endregion
  username            text,                 -- public @username handle if any
  is_forum            boolean     not null default false,
  member_count        int         check (member_count is null or member_count >= 0),
  access_state        text        not null default 'Accessible' check (access_state in ('Accessible', 'Blocked', 'Pending', 'Left')),
  linked_chat_peer_id bigint,               -- discussion group linked to a broadcast channel
  folder_id           int,                  -- MTProto dialog folder / archive bucket
  pts                 bigint,               -- per-channel/supergroup MTProto pts cursor
  last_message_id     bigint,
  last_message_at     timestamptz,

  --region include(state, Active, Muted, Archived, Deleted)
  state text not null default 'Active' check (state in ('Active', 'Muted', 'Archived', 'Deleted')),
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

  unique (tid, id),
  unique (tid, telegram_account_id, id),
  foreign key (tid, telegram_account_id) references telegram_account (tid, id) on delete cascade
);

create unique index if not exists telegram_chat_peer_active_key
  on telegram_chat (tid, telegram_account_id, peer_id)
  where deleted_at is null;
