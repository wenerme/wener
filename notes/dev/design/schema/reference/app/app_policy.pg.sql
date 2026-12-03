create table if not exists app_policy
(
  --region include(id, prefix=apppol)
  id  text primary key default gen_type_id('apppol'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  name        text  not null unique,
  description text,
  attributes  jsonb not null default '{}'::jsonb,

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
