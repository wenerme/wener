-- One local view of a GitLab deployment. The URL is a locator, not an identity.
create table if not exists gitlab_instance
(
  --region include(id, prefix=glinst, tid)
  id  text primary key default gen_type_id('glinst'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  instance_key text not null check (btrim(instance_key) <> ''),
  view_key     text not null check (btrim(view_key) <> ''),
  base_url     text check (btrim(base_url) <> ''),
  title        text,

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  unique (tid, id),
  unique (tid, instance_key, view_key)
);
