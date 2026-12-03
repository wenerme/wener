-- Unified channel conversation read model; threads/topics are grouped within a conversation via thread_id / external_thread_id
create table if not exists channel_conversation
(
  --region include(id, prefix=chcv)
  id  text primary key default gen_type_id('chcv'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id               text        not null references channel (id),
  external_conversation_id text        not null,
  type                     text        not null default 'Direct' check (type in ('Direct', 'Group', 'Channel')),
  --region include(fields, title)
  title text not null default '',
  --endregion
  title_override           text,
  avatar_url               text,

  --region include(state, Active, Archived)
  state text not null default 'Active' check (state in ('Active', 'Archived')),
  --endregion
  last_message_at          timestamptz,
  last_message_id          text,
  unread_count             integer     not null default 0,
  last_read_at             timestamptz,

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (channel_id, external_conversation_id)
);
