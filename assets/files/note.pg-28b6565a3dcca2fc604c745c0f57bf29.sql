-- Standalone or entity-attached note; shared across modules (e.g. CRM activity)
create table if not exists note
(
  --region include(id, prefix=note, eid, vendor)
  id  text primary key default gen_type_id('note'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  --region relation include(entity)
  entity_type text,
  entity_id   text,
  --endregion relation

  --region content
  title text,
  --region include(content)
  format   text not null default 'PlainText',
  text     text,
  markdown text,
  html     text,
  content  jsonb,
  --endregion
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
  owner_type               text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id                 text,
  owner_user_id            text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
  owner_team_id            text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
  owner_service_account_id text generated always as (case when owner_type = 'ServiceAccount' then owner_id end) stored references service_account (id),
  check ((owner_type is null) = (owner_id is null)),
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

  check ((entity_type is null) = (entity_id is null)),

  --region include(constraints, vendor)
  unique (cid, rid)
  --endregion
);
