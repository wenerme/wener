-- Polymorphic association between label and any business entity
create table if not exists entity_label
(
  --region include(id, prefix=entlab, eid)
  id  text primary key default gen_type_id('entlab'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  label_id text not null references label (id) on delete cascade,
  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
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

  unique (label_id, entity_type, entity_id)
);

-- Optional typed FK projection per domain entity:
-- alter table entity_label
--   add column if not exists account_id text generated always as (case when entity_type = 'Account' then entity_id end) stored references crm_account (id) on delete cascade,
--   add column if not exists contact_id text generated always as (case when entity_type = 'Contact' then entity_id end) stored references crm_contact (id) on delete cascade;
