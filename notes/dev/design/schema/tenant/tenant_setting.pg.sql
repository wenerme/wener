create table if not exists tenant_setting
(
  --region include(id, prefix=tenset, tid)
  id  text primary key default gen_type_id('tenset'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  subject_type text,
  subject_id   text,
  key          text  not null,
  value        jsonb not null,
  schema       jsonb not null default '{}'::jsonb,

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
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
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  unique nulls not distinct (tid, subject_type, subject_id, key)
);
