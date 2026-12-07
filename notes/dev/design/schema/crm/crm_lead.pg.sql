-- Sales lead (prospect before qualification into opportunity/account/contact)
create table if not exists crm_lead
(
  --region include(id, prefix=lead, eid, vendor)
  id  text primary key default gen_type_id('lead'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  --region basic
  title                            text           not null,
  description                      text,
  customer_request                 text,
  contact_name                     text,
  contact_phone                    text,
  entity_image                     text,
  --endregion basic

  --region relation
  parent_account_id                text           references crm_account (id),
  parent_contact_id                text           references crm_contact (id),
  external_customer_type           text,
  external_customer_id             text,
  --endregion relation

  --region qualification
  confirm_interest                 boolean        not null default false,
  evaluate_fit                     boolean        not null default false,
  found_decision_maker             boolean        not null default false,
  schedule_follow_up_time          timestamptz,
  schedule_follow_up_prospect_time timestamptz,
  schedule_follow_up_qualify_time  timestamptz,
  last_on_hold_time                timestamptz,
  --endregion qualification

  --region budget
  estimated_amount                 numeric(15, 2),
  estimated_close_date             date,
  budget_amount                    numeric(15, 2),
  budget_status                    text           check (budget_status in ('NoCommittedBudget', 'MayBuy', 'CanBuy', 'WillBuy')),
  --endregion budget

  --region classification
  topic_type                       text,
  quality_type                     text           check (quality_type in ('Cold', 'Warm', 'Hot')),
  source_type                      text,
  need_level_type                  text           check (need_level_type in ('MustHave', 'ShouldHave', 'GoodToHave', 'NoNeed')),
  need_level_reason                text,
  priority_type                    text           check (priority_type in ('High', 'Medium', 'Low', 'FollowUp', 'Urgent', 'Overdue')),
  --endregion classification

  --region personal
  full_name                        text,
  first_name                       text,
  middle_name                      text,
  last_name                        text,
  birth_date                       date,
  gender_type                      text,
  license_no                       text,
  license_type                     text,
  --endregion personal

  --region company
  company_name                     text,
  company_code                     text,
  industry_name                    text,
  industry_code                    text,
  employee_estimate_count          integer,
  job_title                        text,
  department                       text,
  salutation                       text,
  --endregion company

  --region contact
  mobile_phone                     text,
  business_phone                   text,
  landline_phone                   text,
  alternative_phone                text,
  fax                              text,
  wechat                           text,
  qq                               text,
  email                            text,
  website_url                      text,
  preferred_contact_method_type    text,
  contact_address                  text,
  shipping_address                 text,
  --endregion contact

  --region location
  province                         text,
  city                             text,
  division_code                    text,
  --endregion location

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

  --region include(fields, tags, notes)
  tags  text[] not null default '{}',
  notes text,
  --endregion

  --region include(state, Open, Qualified, Disqualified, status, status_default=New)
  state                text not null default 'Open' check (state in ('Open', 'Qualified', 'Disqualified')),
  status               text not null default 'New',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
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
