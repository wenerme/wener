-- Phone number carrier, geo location, and contact history metadata
create table if not exists phone_number_info
(
  --region include(id, prefix=pninfo, eid)
  id  text primary key default gen_type_id('pninfo'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region basic
  phone_number        text           not null unique,
  salutation          text,
  display_name        text,
  full_name           text,
  provider_type       text,
  --endregion basic

  --region location
  division_code       text,
  province            text,
  city                text,
  area_code           text,
  postal_code         text,
  latitude            numeric(9, 6),
  longitude           numeric(9, 6),
  locations           jsonb, -- {alternatives:[divisionCode,province,city,isp]}
  last_checked_at     timestamptz,
  location_updated_at timestamptz,
  --endregion location

  --region relation
  first_contact_at    timestamptz,
  first_entity_type   text,
  first_entity_id     text,
  last_contact_at     timestamptz,
  last_entity_type    text,
  last_entity_id      text,
  contact_count       integer        not null default 0,
  --endregion relation

  --region include(fields, tags, notes)
  tags  text[] not null default '{}',
  notes text,
  --endregion

  --region include(state, Active, Disabled, Archived, status, status_default=Active)
  state                text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  status               text not null default 'Active',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
