create table if not exists app_user
(
  --region include(id, prefix=appusr)
  id  text primary key default gen_type_id('appusr'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  username     text unique,
  display_name text,

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
