-- Address information (Bill, Ship, Primary, Other)
create table if not exists crm_address
(
  --region include(id, prefix=addr, eid)
  id  text primary key default gen_type_id('addr'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  display_name   text,
  address_type   text, -- Bill, Ship, Primary, Other
  country        text,
  province       text,
  city           text,
  district       text,
  district_code  text,
  postal_code    text,
  contact_name   text,
  mobile_phone   text,
  landline_phone text,
  line1          text,
  line2          text,
  line3          text,

  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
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
