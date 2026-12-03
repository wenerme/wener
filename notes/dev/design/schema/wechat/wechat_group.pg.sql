-- Archived WeChat group chatroom metadata extending a Group wechat_conversation
create table if not exists wechat_group
(
  --region include(id, prefix=wxgrp, tid)
  id  text primary key default gen_type_id('wxgrp'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wechat_account_id      text    not null,
  wechat_conversation_id text    not null,
  chatroom_id            text    not null, -- xxx@chatroom
  --region include(fields, title)
  title text not null default '',
  --endregion
  notice                 text,
  owner_wxid             text,
  member_count           int     not null default 0 check (member_count >= 0),

  --region include(state, Active, Archived, Deleted)
  state text not null default 'Active' check (state in ('Active', 'Archived', 'Deleted')),
  --endregion

  --region include(fields, revision, metadata, raw)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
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
  foreign key (tid, wechat_account_id) references wechat_account (tid, id) on delete cascade,
  foreign key (tid, wechat_conversation_id) references wechat_conversation (tid, id) on delete cascade
);

create unique index if not exists wechat_group_conversation_active_key
  on wechat_group (tid, wechat_conversation_id)
  where deleted_at is null;
