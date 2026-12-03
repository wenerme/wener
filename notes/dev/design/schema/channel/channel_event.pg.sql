-- Append-oriented inbound event inbox projected into conversation/contact/message read models
create table if not exists channel_event
(
  --region include(id, prefix=chev)
  id  text primary key default gen_type_id('chev'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id               text        not null references channel (id),
  conversation_id          text        references channel_conversation (id),
  sender_contact_id        text        references channel_contact (id),
  external_id              text,
  external_conversation_id text        not null,
  conversation_type        text        not null check (conversation_type in ('Direct', 'Group', 'Channel')),
  external_message_id      text,
  external_sender_id       text,
  external_thread_id       text,
  external_timestamp       timestamptz,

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

  unique (channel_id, direction, external_id)
);
