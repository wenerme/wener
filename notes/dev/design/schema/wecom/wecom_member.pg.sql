-- WeCom internal employee / member directory (cid=corp_id, rid=userid)
create table if not exists wecom_member
(
  --region include(id, prefix=wmbr, tid, eid, vendor)
  id  text primary key default gen_type_id('wmbr'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  cid text,
  rid text,
  --endregion

  user_id      text references users (id) on delete set null, -- optional link to internal platform user
  full_name    text,
  display_name text,
  avatar_url   text,
  qr_code      text,
  gender       text check (gender is null or gender in ('Male', 'Female', 'Unknown')),
  position     text,
  mobile       text,
  email        text,
  open_userid  text,

  --region include(state, Active, Disabled, Inactive, Exited)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Inactive', 'Exited')),
  --endregion

  --region include(fields, tags, notes, metadata, raw)
  tags     text[] not null default '{}',
  notes    text,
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
