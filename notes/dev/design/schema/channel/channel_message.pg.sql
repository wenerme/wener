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
  chat_id                   text   not null,
  chat_type                 text   check (chat_type in ('Direct', 'Group', 'Channel')),
  chat_name                 text,
  thread_id                 text,   -- internal discussion thread within the chat
  sequence                  bigint, -- writer-assigned per-chat sequence; null until on the timeline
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
  event_id                  text   unique,
  command_id                text   unique,
  reply_to_message_id       text   references channel_message (id),
  reply_quote               text,   -- quoted snippet from the replied message
  forwarded_from            jsonb,  -- original sender / chat snapshot for forwarded messages
  --endregion relation

  --region external
  external_chat_id          text,
  external_message_id       text check (btrim(external_message_id) <> ''),
  external_thread_id        text,   -- upstream thread identifier within the chat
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
  is_recalled               boolean     not null default false,
  recalled_at               timestamptz, -- source recall time, if provided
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

  foreign key (channel_id, chat_id) references channel_chat (channel_id, id),
  foreign key (channel_id, event_id) references channel_event (channel_id, id),
  foreign key (channel_id, chat_id, command_id) references channel_command (channel_id, chat_id, id),
  check (is_recalled or recalled_at is null),
  unique (channel_id, chat_id, external_message_id),
  unique (channel_id, channel_sequence),
  unique (chat_id, sequence)
);

create or replace trigger trg_channel_message_sequence
  before insert on channel_message
  for each row
  execute function assign_channel_message_sequence_trg();
