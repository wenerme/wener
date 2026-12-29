create table if not exists feishu_user
(
  --region include(id, prefix=fsusr, tid)
  id  text primary key default gen_type_id('fsusr'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  feishu_installation_id text not null,
  rid          text not null check (btrim(rid) <> ''), -- open_id
  user_id      text,          -- Feishu tenant-scoped user_id, not a local FK
  union_id     text,
  display_name text,

  raw         jsonb       not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, feishu_installation_id, rid),
  foreign key (tid, feishu_installation_id) references feishu_installation (tid, id)
);
