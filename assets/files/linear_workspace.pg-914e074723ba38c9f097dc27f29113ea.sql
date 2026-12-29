-- A remote Linear organization as seen through one stable authorization view.
create table if not exists linear_workspace
(
  --region include(id, prefix=linws, tid)
  id  text primary key default gen_type_id('linws'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  organization_rid text not null check (btrim(organization_rid) <> ''),
  view_key         text not null check (btrim(view_key) <> ''), -- stable local key, not a credential

  unique (tid, id),
  unique (tid, organization_rid, view_key)
);
