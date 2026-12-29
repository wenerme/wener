-- Append-oriented inbound event inbox projected into chat/contact/message read models
create table if not exists channel_event
(
  --region include(id, prefix=chev)
  id  text primary key default gen_type_id('chev'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id         text        not null references channel (id),
  chat_id            text,
  sender_contact_id  text        references channel_contact (id),
  external_id        text,
  dedupe_key         text        check (btrim(dedupe_key) <> ''), -- optional stream-scoped event identity
  external_chat_id   text        not null,
  chat_type          text        not null check (chat_type in ('Direct', 'Group', 'Channel')),
  external_message_id text,
  external_sender_id text,
  external_thread_id text,
  external_timestamp timestamptz,

  direction                text        not null default 'Inbound' check (direction in ('Inbound', 'Outbound')),
  type                     text        not null,
  sender                   jsonb       not null default '{}'::jsonb,
  content                  jsonb,
  payload                  jsonb       not null default '{}'::jsonb,

  --region include(status, Pending, Processed, Failed, Ignored, Sent)
  status text not null default 'Pending' check (status in ('Pending', 'Processed', 'Failed', 'Ignored', 'Sent')),
  --endregion
  error_code               text,
  error_message            text,

  occurred_at              timestamptz,
  received_at              timestamptz not null default current_timestamp,
  processed_at             timestamptz,
  sent_at                  timestamptz,

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (channel_id, id),
  foreign key (channel_id, chat_id) references channel_chat (channel_id, id) on delete set null (chat_id)
);

-- Scoped event keys and upstream IDs have independent namespaces.
create unique index if not exists channel_event_scoped_key
  on channel_event (channel_id, direction, dedupe_key) where dedupe_key is not null;
create unique index if not exists channel_event_external_key
  on channel_event (channel_id, direction, external_id) where dedupe_key is null and external_id <> '';
