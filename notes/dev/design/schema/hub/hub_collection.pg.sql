create table if not exists hub_collection
(
  --region include(id, prefix=hubc)
  id  text primary key default gen_type_id('hubc'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  owner_user_id text not null references users (id),
  --region include(fields, title, summary, description)
  title       text not null default '',
  summary     text,
  description text,
  --endregion
  cover_url     text,

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion

  --region include(state, Active, Archived)
  state text not null default 'Active' check (state in ('Active', 'Archived')),
  --endregion

  --region include(fields, tags, revision, metadata)
  tags     text[] not null default '{}',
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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
