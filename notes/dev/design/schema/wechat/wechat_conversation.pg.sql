-- Archived WeChat conversation index (direct chat, group chatroom, official account, system feed)
create table if not exists wechat_conversation
(
  --region include(id, prefix=wxconv, tid)
  id  text primary key default gen_type_id('wxconv'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wechat_account_id      text        not null,
  source_conversation_id text        not null, -- talker wxid or xxx@chatroom
  conversation_type      text        not null default 'Unknown' check (conversation_type in ('Direct', 'Group', 'Official', 'System', 'Unknown')),
  --region include(fields, title)
  title text not null default '',
  --endregion
  member_count           int         not null default 0 check (member_count >= 0),
  message_count          bigint      not null default 0 check (message_count >= 0),
  last_message_at        timestamptz,
  last_message_preview   text,

  --region include(state, Active, Muted, Archived, Deleted, Unknown)
  state text not null default 'Active' check (state in ('Active', 'Muted', 'Archived', 'Deleted', 'Unknown')),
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
  unique (tid, wechat_account_id, id),
  foreign key (tid, wechat_account_id) references wechat_account (tid, id) on delete cascade
);

create unique index if not exists wechat_conversation_source_active_key
  on wechat_conversation (tid, wechat_account_id, source_conversation_id)
  where deleted_at is null;
