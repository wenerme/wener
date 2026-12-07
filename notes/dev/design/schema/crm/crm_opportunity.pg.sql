-- Sales opportunity
create table if not exists crm_opportunity
(
  --region include(id, prefix=opp, eid, vendor)
  id  text primary key default gen_type_id('opp'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  originating_lead_id text references crm_lead (id),
  title               text not null,
  description         text,
  customer_need       text,

  --region include(fields, tags, notes)
  tags  text[] not null default '{}',
  notes text,
  --endregion

  --region include(state, Open, Won, Lost, status, status_default=Processing)
  state                text not null default 'Open' check (state in ('Open', 'Won', 'Lost')),
  status               text not null default 'Processing',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion

  --region include(customer)
  customer_type text check (customer_type in ('Account', 'Contact')),
  customer_id   text,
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
