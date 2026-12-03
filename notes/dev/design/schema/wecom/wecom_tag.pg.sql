-- WeCom enterprise customer tag (cid=corp_id, rid=tag_id)
create table if not exists wecom_tag
(
  --region include(id, prefix=wtag, tid, eid, vendor)
  id  text primary key default gen_type_id('wtag'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  cid text,
  rid text,
  --endregion

  group_rid     text,   -- WeCom tag group_id
  group_name    text,
  display_name  text   not null,
  display_order bigint not null default 0,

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

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  unique (tid, id),
  unique (tid, cid, rid)
);
