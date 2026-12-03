-- WeChat contact label / tag definition scoped to a wechat_account
create table if not exists wechat_tag
(
  --region include(id, prefix=wxtag, tid)
  id  text primary key default gen_type_id('wxtag'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wechat_account_id text not null,
  source_tag_id     text,
  --region include(fields, title)
  title text not null default '',
  --endregion
  color             text not null default 'Slate' check (color in ('Slate', 'Blue', 'Violet', 'Amber', 'Emerald')),

  --region include(state, Active, Archived)
  state text not null default 'Active' check (state in ('Active', 'Archived')),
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
  foreign key (tid, wechat_account_id) references wechat_account (tid, id) on delete cascade
);

create unique index if not exists wechat_tag_title_active_key
  on wechat_tag (tid, wechat_account_id, title)
  where deleted_at is null;
