create table if not exists feishu_message_resource
(
  --region include(id, prefix=fsmsgres, tid)
  id  text primary key default gen_type_id('fsmsgres'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  feishu_installation_id text not null,
  rid           text not null check (btrim(rid) <> ''),
  message_rid   text not null check (message_rid ~ '[^[:space:]]'),
  resource_type text not null check (resource_type in ('image', 'file')), -- API query type
  resource_key  text not null check (resource_key ~ '[^[:space:]]'), -- image_key or file_key from message content
  file_name     text,

  raw         jsonb       not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, feishu_installation_id, rid),
  foreign key (tid, feishu_installation_id) references feishu_installation (tid, id),
  check (rid = char_length(message_rid)::text || ':' || message_rid || ':' || resource_type || ':' || resource_key)
);

create index if not exists feishu_message_resource_message_idx
  on feishu_message_resource (tid, feishu_installation_id, message_rid);
