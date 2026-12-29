-- One immutable form version per row. Retiring a version only prevents new bindings.
create table if not exists case_definition
(
  --region include(id, prefix=casedef, tid)
  id  text primary key default gen_type_id('casedef'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  key               text not null check (btrim(key) <> ''),
  type              text not null check (btrim(type) <> ''),
  version           text not null check (btrim(version) <> ''),
  title             text not null check (btrim(title) <> ''),
  description       text,
  attributes_schema jsonb not null check (check_json_object(attributes_schema)),
  form_config       jsonb not null default '{}'::jsonb check (check_json_object(form_config)),
  retired_at        timestamptz,

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  unique (tid, key, type, version)
);
