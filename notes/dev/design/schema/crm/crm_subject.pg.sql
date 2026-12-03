-- Hierarchical subject taxonomy
create table if not exists crm_subject
(
  --region include(id, prefix=subj, eid)
  id  text primary key default gen_type_id('subj'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  parent_id   text references crm_subject (id),
  title       text not null,
  description text,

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
