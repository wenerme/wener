-- Archived member roster within a WeChat group
create table if not exists wechat_group_member
(
  --region include(id, prefix=wxgmb, tid)
  id  text primary key default gen_type_id('wxgmb'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  group_id        text        not null,
  contact_id      text,
  wxid            text        not null,
  display_name    text,
  group_nickname  text,
  member_role     text        not null default 'Member' check (member_role in ('Owner', 'Admin', 'Member')),
  invited_by_wxid text,
  joined_at       timestamptz,

  --region include(state, Active, Removed)
  state text not null default 'Active' check (state in ('Active', 'Removed')),
  --endregion

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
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
  foreign key (tid, group_id) references wechat_group (tid, id) on delete cascade,
  foreign key (tid, contact_id) references wechat_contact (tid, id) on delete set null (contact_id)
);

create unique index if not exists wechat_group_member_active_key
  on wechat_group_member (tid, group_id, wxid)
  where deleted_at is null;
