-- WeCom external customer contact (WeChat user or external WeCom user; cid=corp_id, rid=external_userid)
create table if not exists wecom_contact
(
  --region include(id, prefix=wcon, tid, eid, vendor)
  id  text primary key default gen_type_id('wcon'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  cid text,
  rid text,
  --endregion

  full_name            text,
  display_name         text,
  avatar_url           text,
  gender               text check (gender is null or gender in ('Male', 'Female', 'Unknown')),
  contact_type         text not null default 'Unknown' check (contact_type in ('WechatUser', 'WecomUser', 'Unknown')),
  job_position         text,
  company_display_name text,
  company_full_name    text,
  external_corp_id     text,
  openid               text,
  unionid              text,

  --region crm_link
  crm_account_id       text references crm_account (id) on delete set null,
  crm_contact_id       text references crm_contact (id) on delete set null,
  --endregion crm_link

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
