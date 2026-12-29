-- Fidelity wide archive table for Telegram messages (supports edits via telegram_message_revision & albums via media_group_id)
create table if not exists telegram_message
(
  --region include(id, prefix=tgmsg, tid)
  id  text primary key default gen_type_id('tgmsg'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region location
  telegram_account_id text        not null,
  telegram_chat_id    text        not null,
  telegram_topic_id   text,
  chat_peer_id        bigint      not null,
  chat_type           text        check (chat_type in ('Private', 'Group', 'Supergroup', 'Channel', 'Unknown')),
  chat_title          text,
  source_message_id   bigint      not null, -- Telegram per-chat / per-account monotonic message_id
  thread_id           bigint,               -- Telegram message_thread_id / forum topic_id
  media_group_id      text,                 -- Telegram media_group_id / MTProto grouped_id for album aggregation
  --endregion location

  --region sender
  sender_contact_id   text,
  sender_peer_id      bigint,               -- user_id or sender_chat_id
  sender_type         text        check (sender_type in ('User', 'Bot', 'Chat', 'Channel', 'Anonymous', 'Unknown')),
  sender_username     text,
  sender_display_name text,
  post_author         text,                 -- channel post author signature
  --endregion sender

  --region relation
  reply_to_message_id text,
  reply_to_source_id  bigint,
  reply_quote         text,
  forwarded_from      jsonb,                -- forward_origin / fwd_from lossless snapshot
  --endregion relation

  --region content
  direction           text        not null default 'Unknown' check (direction in ('Inbound', 'Outbound', 'System', 'Unknown')),
  kind                text        not null default 'Message' check (kind in ('Message', 'Service', 'ChannelPost')),
  type                text        not null default 'Text', -- Text, Photo, Video, Audio, Voice, VideoNote, Document, Animation, Sticker, Poll, Location, Contact, Dice, Story, Service, Unknown
  text                text,                 -- plain text or media caption (lossless)
  markdown            text,                 -- optional rendered markdown
  html                text,                 -- optional rendered html
  entities            jsonb,                -- UTF-16 offset MessageEntity array (mentions, links, formatting, custom_emoji)
  reaction            jsonb,                -- reaction summary object: {count, counts: {<key>: num}, items?: [{key, by, at, ...}]}
  reply_markup        jsonb,                -- inline keyboard / button markup snapshot
  message_at          timestamptz not null,
  edited_at           timestamptz,
  deleted_at          timestamptz,          -- observed deletion timestamp (row kept for archival fidelity)
  --endregion content

  --region flags
  is_me               boolean,                                  -- null = unknown / unresolved
  mention_me          boolean,                                  -- null = unknown / unsupported
  has_media           boolean     not null default false,
  media_count         int         not null default 0 check (media_count >= 0),
  views               int         check (views is null or views >= 0),
  forwards            int         check (forwards is null or forwards >= 0),
  revision_count      int         not null default 1 check (revision_count >= 1),
  --endregion flags

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, id),
  unique (tid, telegram_account_id, id),
  unique (tid, telegram_chat_id, source_message_id),
  foreign key (tid, telegram_account_id) references telegram_account (tid, id) on delete cascade,
  foreign key (tid, telegram_account_id, telegram_chat_id) references telegram_chat (tid, telegram_account_id, id) on delete cascade,
  foreign key (tid, telegram_chat_id, telegram_topic_id) references telegram_topic (tid, telegram_chat_id, id) on delete set null (telegram_topic_id),
  foreign key (tid, telegram_account_id, sender_contact_id) references telegram_contact (tid, telegram_account_id, id) on delete set null (sender_contact_id),
  foreign key (tid, telegram_account_id, reply_to_message_id) references telegram_message (tid, telegram_account_id, id) on delete set null (reply_to_message_id)
);
