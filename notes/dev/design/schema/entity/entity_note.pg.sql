-- Reusable note attached to an optional entity (or standalone)
create table if not exists entity_note
(
  --region include(id, prefix=entnt, eid)
  id  text primary key default gen_type_id('entnt'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region relation
  entity_type text,
  entity_id   text,
  --endregion relation

  --region content
  title       text,
  text        text,
  markdown    text,
  content     jsonb,
  --endregion content

  --region include(fields, tags, pinned_at, revision, metadata)
  tags      text[] not null default '{}',
  pinned_at timestamptz,
  revision  bigint not null default 1,
  metadata  jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion

  --region include(owner, generated)
  owner_type    text,
  owner_id      text,
  owner_user_id text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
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
