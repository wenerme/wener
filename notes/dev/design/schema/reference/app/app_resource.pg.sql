create table if not exists app_resource
(
  --region include(id, prefix=appres)
  id  text primary key default gen_type_id('appres'),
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
