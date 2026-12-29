-- Unified channel chat (conversation) read model; message threads are scoped to a chat
create table if not exists channel_chat
(
  --region include(id, prefix=chchat)
  id  text primary key default gen_type_id('chchat'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id            text        not null references channel (id),
  external_chat_id      text        not null,
  type                  text        not null default 'Direct' check (type in ('Direct', 'Group', 'Channel')),
  --region include(fields, title)
  title text not null default '',
  --endregion
  avatar_url            text,

  --region include(state, Active, Archived)
  state text not null default 'Active' check (state in ('Active', 'Archived')),
  --endregion
  last_message_at       timestamptz,
  last_message_id       text,
  last_message_sequence bigint      check (last_message_sequence is null or last_message_sequence >= 0),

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
  unique (channel_id, external_chat_id)
);
