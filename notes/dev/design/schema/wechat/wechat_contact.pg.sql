-- Archived WeChat contact (friend, group chatroom, official account, enterprise contact)
create table if not exists wechat_contact
(
  --region include(id, prefix=wxcon, tid)
  id  text primary key default gen_type_id('wxcon'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wechat_account_id text        not null,
  wxid              text        not null, -- wxid_..., xxx@chatroom, gh_..., xxx@openim
  alias             text,
  contact_type      text        not null default 'Unknown' check (contact_type in ('Self', 'Contact', 'Group', 'Official', 'OpenIm', 'Unknown')),
  display_name      text,
  remark_name       text,
  avatar_url        text,
  gender            text        check (gender is null or gender in ('Male', 'Female', 'Unknown')),
  region            text,
  signature         text,
  is_self           boolean     not null default false,

  --region include(state, Active, Deleted, Hidden, Unknown)
  state text not null default 'Active' check (state in ('Active', 'Deleted', 'Hidden', 'Unknown')),
  --endregion

  --region include(fields, revision, metadata, raw)
  revision bigint not null default 1,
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
  unique (tid, wechat_account_id, id),
  foreign key (tid, wechat_account_id) references wechat_account (tid, id) on delete cascade
);

create unique index if not exists wechat_contact_wxid_active_key
  on wechat_contact (tid, wechat_account_id, wxid)
  where deleted_at is null;
