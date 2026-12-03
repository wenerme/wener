-- Association between wechat_contact and wechat_tag
create table if not exists wechat_contact_tag
(
  --region include(id, prefix=wxctag, tid)
  id  text primary key default gen_type_id('wxctag'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  contact_id text not null,
  tag_id     text not null,

  --region include(state, Active, Removed)
  state text not null default 'Active' check (state in ('Active', 'Removed')),
  --endregion

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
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

  foreign key (tid, contact_id) references wechat_contact (tid, id) on delete cascade,
  foreign key (tid, tag_id) references wechat_tag (tid, id) on delete cascade
);

create unique index if not exists wechat_contact_tag_active_key
  on wechat_contact_tag (tid, contact_id, tag_id)
  where deleted_at is null;
