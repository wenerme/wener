-- Entity-level allow grant for fine-grained resource authorization (User, Team, or ServiceAccount subject)
create table if not exists entity_access_control
(
  --region include(id, prefix=eac)
  id  text primary key default gen_type_id('eac'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region target
  --region include(entity, required)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  --endregion target

  --region subject
  subject_type               text not null check (subject_type in ('User', 'Team', 'ServiceAccount')),
  subject_id                 text not null,
  user_subject_id            text generated always as (case when subject_type = 'User' then subject_id end) stored references users (id) on delete restrict,
  team_subject_id            text generated always as (case when subject_type = 'Team' then subject_id end) stored references team (id) on delete restrict,
  service_account_subject_id text generated always as (case when subject_type = 'ServiceAccount' then subject_id end) stored references service_account (id) on delete restrict,
  --endregion subject

  action          text        not null check (action in ('read', 'use', 'manage')),
  expires_at      timestamptz,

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

  check (num_nonnulls(user_subject_id, team_subject_id, service_account_subject_id) = 1)
);

create unique index if not exists entity_access_control_active_key
  on entity_access_control (entity_type, entity_id, subject_type, subject_id, action)
  where deleted_at is null;
