-- RBAC role definition; assigned to subjects via auth_subject_role
create table if not exists auth_role
(
  --region include(id, prefix=arol)
  id  text primary key default gen_type_id('arol'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(fields, key, title, description)
  key         text not null,
  title       text not null default '',
  description text,
  --endregion

  system_managed boolean not null default false,
  scopes         text[]  not null default '{}',

  --region include(state, Active, Disabled, Archived)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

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

  unique (key),
  check (deleted_at is null or state = 'Archived')
);
