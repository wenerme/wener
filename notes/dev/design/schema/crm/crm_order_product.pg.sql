-- Sales order line item
create table if not exists crm_order_product
(
  --region include(id, prefix=ordprd, eid)
  id  text primary key default gen_type_id('ordprd'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  order_id               text           not null references crm_order (id) on delete cascade,
  title                  text,
  description            text,

  product_id             text,
  product_eid            text,
  product_title          text,
  line_item_number       integer,

  price_per_unit         numeric(15, 2) not null default 0,
  quantity               numeric(15, 2) not null default 0,
  base_amount            numeric(15, 2) not null default 0,
  extended_amount        numeric(15, 2) not null default 0,
  manual_discount_amount numeric(15, 2) not null default 0,
  volume_discount_amount numeric(15, 2) not null default 0,
  tax_amount             numeric(15, 2) not null default 0,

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
