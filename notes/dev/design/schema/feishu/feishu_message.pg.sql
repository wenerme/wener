create table if not exists feishu_message
(
  --region include(id, prefix=fsmsg, tid)
  id  text primary key default gen_type_id('fsmsg'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  feishu_installation_id text not null,
  rid                text not null check (btrim(rid) <> ''), -- message_id
  chat_rid           text,
  root_message_rid   text,
  parent_message_rid text,
  upper_message_rid  text,
  thread_rid         text,
  sender_rid         text,
  sender_id_type     text,
  sender_type        text,
  sender_tenant_key  text,

  message_type      text,
  content           text, -- Feishu's JSON-encoded content string
  source_created_at timestamptz,
  source_updated_at timestamptz,
  source_updated    boolean, -- Feishu updated flag; NULL means unknown

  raw         jsonb       not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, feishu_installation_id, rid),
  foreign key (tid, feishu_installation_id) references feishu_installation (tid, id)
);

create index if not exists feishu_message_chat_idx
  on feishu_message (tid, feishu_installation_id, chat_rid, source_created_at, rid);
