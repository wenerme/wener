-- A user's personal entry for a saved phone number; independent of lookup results
create table if not exists user_phone_number
(
  --region include(id, prefix=upn)
  id  text primary key default gen_type_id('upn'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(user)
  user_id text not null references users (id) on delete cascade,
  --endregion
  phone_number text not null check (check_phone_number(phone_number, require_e164 => true)),
  display_name text,
  full_name    text,
  salutation   text,

  --region include(fields, tags, notes, revision)
  tags     text[] not null default '{}',
  notes    text,
  revision bigint not null default 1,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  unique (user_id, phone_number)
);
