-- Service fulfillment order derived from a sales order
create table if not exists crm_service_order
(
  --region include(id, prefix=svcord, eid, vendor)
  id  text primary key default gen_type_id('svcord'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  --region relation
  order_id             text        references crm_order (id),
  primary_contact_id   text        references crm_contact (id),
  alternate_contact_id text        references crm_contact (id),
  --endregion relation

  --region basic
  title                text        not null,
  description          text,
  order_number         text,
  source_type          text,
  source_order_number  text,
  service_type         text,
  --endregion basic

  --region timing
  submit_time          timestamptz,
  start_time           timestamptz,
  end_time             timestamptz,
  --endregion timing

  --region location
  province             text,
  city                 text,
  division_code        text,
  --endregion location

  --region contact
  contact_name         text,
  contact_phone        text,
  --endregion contact

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(state, Pending, Processing, Completed, Cancelled, status, status_default=New)
  state                text not null default 'Pending' check (state in ('Pending', 'Processing', 'Completed', 'Cancelled')),
  status               text not null default 'New',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion

  --region include(customer, required)
  customer_type text not null check (customer_type in ('Account', 'Contact')),
  customer_id   text not null,
  account_id    text generated always as (case when customer_type = 'Account' then customer_id end) stored references crm_account (id),
  contact_id    text generated always as (case when customer_type = 'Contact' then customer_id end) stored references crm_contact (id),
  --endregion

  --region include(owner, generated)
  owner_type               text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  check ((owner_type is null) = (owner_id is null)),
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

  --region include(constraints, vendor)
  unique (cid, rid)
  --endregion
);
