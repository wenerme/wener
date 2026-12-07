-- Order / quote pricing summary
create table if not exists crm_price
(
  --region include(id, prefix=price, eid)
  id  text primary key default gen_type_id('price'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  discount_amount                 numeric(15, 2) not null default 0,
  discount_percent                numeric(15, 2) not null default 0,
  freight_amount                  numeric(15, 2) not null default 0,
  total_tax_amount                numeric(15, 2) not null default 0,
  total_line_item_amount          numeric(15, 2) not null default 0,
  total_line_item_discount_amount numeric(15, 2) not null default 0,
  total_discount_amount           numeric(15, 2) not null default 0,
  total_amount                    numeric(15, 2) not null default 0,
  currency                        text           not null default 'CNY',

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
