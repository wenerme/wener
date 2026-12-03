create table if not exists app_role
(
  --region include(id, prefix=approl)
  id  text primary key default gen_type_id('approl'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  name        text not null unique,
  description text,

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
