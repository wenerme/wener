-- Stable identity for one app installation and authorization view, not a runtime connection.
create table if not exists feishu_installation
(
  --region include(id, prefix=fsinst, tid)
  id  text primary key default gen_type_id('fsinst'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  platform   text not null check (platform in ('Feishu', 'Lark')),
  app_id     text not null check (btrim(app_id) <> ''),
  tenant_key text not null check (btrim(tenant_key) <> ''), -- installed tenant
  view_key   text not null check (btrim(view_key) <> ''), -- stable, non-secret view key

  unique (tid, id),
  unique (tid, platform, app_id, tenant_key, view_key)
);
