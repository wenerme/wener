create table if not exists feishu_chat
(
  --region include(id, prefix=fschat, tid)
  id  text primary key default gen_type_id('fschat'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  feishu_installation_id text not null,
  rid       text not null check (btrim(rid) <> ''), -- chat_id
  title     text,
  chat_mode text,          -- Feishu chat_mode, including p2p

  raw         jsonb       not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, feishu_installation_id, rid),
  foreign key (tid, feishu_installation_id) references feishu_installation (tid, id)
);
