-- Outbound channel command outbox (Send, Edit, Delete, Typing, React, Unreact)
create table if not exists channel_command
(
  --region include(id, prefix=chcmd)
  id  text primary key default gen_type_id('chcmd'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id           text        not null references channel (id),
  chat_id              text        not null,
  --region include(idempotency, required)
  idempotency_key text not null,
  --endregion
  type                 text        not null default 'Send' check (type in ('Send', 'Edit', 'Delete', 'Typing', 'React', 'Unreact')),

  external_chat_id     text        not null,
  chat_type            text        not null check (chat_type in ('Direct', 'Group', 'Channel')),
  thread_id                text,
  external_thread_id       text,
  content                  jsonb,
  external_message_id      text,
  target_message_id        text, -- references channel_message (id); avoids cyclic DDL dependency with channel_message.command_id
  external_reply_to_id     text,

  --region include(status, Pending, Processing, Sent, Failed, Cancelled, DeliveryUnknown, PartiallySent)
  status text not null default 'Pending' check (status in ('Pending', 'Processing', 'Sent', 'Failed', 'Cancelled', 'DeliveryUnknown', 'PartiallySent')),
  --endregion
  attempt_count            integer     not null default 0,
  max_attempts             integer     not null default 3,
  available_at             timestamptz not null default current_timestamp,
  processing_at            timestamptz,
  sent_at                  timestamptz,
  error_code               text,
  error_message            text,
  result                   jsonb       not null default '{}'::jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  foreign key (channel_id, chat_id) references channel_chat (channel_id, id),
  unique (channel_id, chat_id, id),
  unique (channel_id, idempotency_key)
);
