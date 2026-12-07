-- Per-user read watermark, unread counters, and personal preferences for a channel chat
create table if not exists channel_chat_user_state
(
  --region include(id, prefix=chcus)
  id  text primary key default gen_type_id('chcus'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  chat_id              text        not null references channel_chat (id) on delete cascade,
  --region include(user, on_delete=cascade)
  user_id text not null references users (id) on delete cascade,
  --endregion

  --region read
  last_read_sequence   bigint      check (last_read_sequence is null or last_read_sequence >= 0),
  last_read_message_id text        references channel_message (id) on delete set null,
  last_read_at         timestamptz,
  unread_count         integer     not null default 0 check (unread_count >= 0),
  unread_mention_count integer     not null default 0 check (unread_mention_count >= 0),
  marked_unread_at     timestamptz, -- explicit "mark as unread" timestamp independent of unread_count
  --endregion read

  --region preferences
  title_override       text,        -- personal chat title; null uses channel_chat.title
  notify_level         text        not null default 'All' check (notify_level in ('All', 'Mentions', 'None')),
  pinned_at            timestamptz,
  muted_until          timestamptz,
  archived_at          timestamptz,
  --endregion preferences

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (chat_id, user_id)
);

create index if not exists channel_chat_user_state_user_unread
  on channel_chat_user_state (user_id)
  where unread_count > 0 or marked_unread_at is not null;
