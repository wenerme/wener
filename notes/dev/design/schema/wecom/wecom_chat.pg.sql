-- WeCom external group chat (customer group; cid=corp_id, rid=chat_id)
create table if not exists wecom_chat
(
  --region include(id, prefix=wchat, tid, eid, vendor)
  id  text primary key default gen_type_id('wchat'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  cid text,
  rid text,
  --endregion

  display_name      text,
  full_name         text,
  owner_member_id   text,
  notice            text,
  member_version    text,
  last_message_id   text,
  last_message_at   timestamptz,

  --region crm_link
  crm_account_id    text references crm_account (id) on delete set null,
  crm_contact_id    text references crm_contact (id) on delete set null,
  --endregion crm_link

  --region include(state, Active, Dismissed, Archived)
  state text not null default 'Active' check (state in ('Active', 'Dismissed', 'Archived')),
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
  unique (tid, cid, rid),
  foreign key (tid, owner_member_id) references wecom_member (tid, id) on delete set null (owner_member_id)
);
