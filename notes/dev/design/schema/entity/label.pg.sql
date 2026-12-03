-- Predefined entity label catalog (distinct from free-form tags text[])
create table if not exists label
(
  --region include(id, prefix=lab, eid)
  id  text primary key default gen_type_id('lab'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  title        text   not null unique,
  code         text   unique,
  description  text,
  --region include(order, type=bigint)
  display_order bigint not null default nextval('entity_display_order_seq'),
  --endregion
  style        jsonb,
  entity_types text[] not null default '{}',

  --region include(state, Active, Disabled, Archived, status, status_default=Active)
  state                text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  status               text not null default 'Active',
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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
