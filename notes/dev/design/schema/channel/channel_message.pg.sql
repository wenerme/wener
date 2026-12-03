-- Denormalized wide read model for channel messages (avoids hot-path joins & preserves point-in-time snapshots)
create table if not exists channel_message
(
  --region include(id, prefix=chmsg)
  id  text primary key default gen_type_id('chmsg'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region location
  channel_id                text   not null references channel (id),
  channel_type              text,
  conversation_id           text   not null references channel_conversation (id),
  conversation_type         text   check (conversation_type in ('Direct', 'Group', 'Channel')),
  conversation_name         text,
  thread_id                 text,   -- internal thread / sub-topic grouping id within conversation (built-in IM & unified routing)
  sequence                  bigint, -- per-conversation monotonic timeline sequence
  channel_sequence          bigint, -- per-channel commit-order sequence for Inbound messages
  --endregion location

  --region sender
  sender_contact_id         text   references channel_contact (id),
  sender_type               text   check (sender_type in ('User', 'Bot', 'Service', 'Unknown')),
  sender_name               text,   -- username / login handle snapshot
  sender_display_name       text,   -- human-facing display name snapshot
  sender_avatar_url         text,
  sender                    jsonb  not null default '{}'::jsonb,
  --endregion sender

  --region relation
  event_id                  text   unique references channel_event (id),
  command_id                text   unique references channel_command (id),
  reply_to_message_id       text   references channel_message (id),
  reply_quote               text,   -- quoted snippet from the replied message
  forwarded_from            jsonb,  -- original sender / chat snapshot for forwarded messages
  --endregion relation

  --region external
  external_conversation_id  text,
  external_message_id       text,
  external_thread_id        text,   -- upstream thread or forum topic id within conversation
  external_message_group_id text,   -- album / media group id (e.g. Telegram media_group_id / grouped_id)
  external_sender_id        text,   -- upstream sender id
  external_reply_to_id      text,   -- upstream replied message id
  --endregion external

  --region content
  direction                 text        not null check (direction in ('Inbound', 'Outbound', 'System')),
  kind                      text        not null default 'Message' check (kind in ('Message', 'System', 'Notification')),
  type                      text        not null default 'Text', -- Text, Image, Video, Audio, Voice, File, Sticker, Location, Contact, Card, Poll, Media, Mixed, Unknown
  content                   jsonb       not null default '[]'::jsonb,
  text                      text,       -- plain text representation (search / fallback)
  markdown                  text,       -- markdown representation
  html                      text,       -- html representation
  reaction                  jsonb,      -- reaction summary object: {count, counts: {<key>: num}, items?: [{key, by, at, ...}]}
  message_at                timestamptz not null default current_timestamp,
  edited_at                 timestamptz,
  recalled_at               timestamptz, -- non-null when message has been recalled/revoked (distinct from deleted_at)
  --endregion content

  --region flags
  is_me                     boolean,                            -- null = unknown / unresolved; true = sent by this channel's own account/bot
  mention_me                boolean,                            -- null = unknown / unsupported; true = mentions this channel's own account/bot
  mention_all               boolean,                            -- null = unknown / unsupported; true = mentions all members (@all / @everyone)
  mentions                  text[]      not null default '{}',  -- mentioned external/contact ids
  --endregion flags

  --region include(status, Sending, Sent, Failed, DeliveryUnknown, PartiallySent, default=Sent)
  status text not null default 'Sent' check (status in ('Sending', 'Sent', 'Failed', 'DeliveryUnknown', 'PartiallySent')),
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

  unique (channel_id, channel_sequence),
  unique (conversation_id, sequence)
);

create or replace trigger trg_channel_message_sequence
  before insert on channel_message
  for each row
  execute function assign_channel_message_sequence_trg();
