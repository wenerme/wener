-- Shared display and lookup information for a canonical E.164 number
create table if not exists phone_number_info
(
  --region include(id, prefix=pninfo, eid)
  id  text primary key default gen_type_id('pninfo'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region basic
  phone_number  text not null unique check (check_phone_number(phone_number, require_e164 => true)),
  display_name  text, -- shared directory name, never copied from a personal address book
  provider_type text,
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
