-- Approval workflow for requesting entity-level access; approval creates/merges an entity_access_control grant
create table if not exists access_request
(
  --region include(id, prefix=acr)
  id  text primary key default gen_type_id('acr'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region target
  target_type        text not null,
  target_id          text not null,
  --endregion target

  --region subject
  subject_type               text not null check (subject_type in ('User', 'Team', 'ServiceAccount')),
  subject_id                 text not null,
  user_subject_id            text generated always as (case when subject_type = 'User' then subject_id end) stored references users (id) on delete restrict,
  team_subject_id            text generated always as (case when subject_type = 'Team' then subject_id end) stored references team (id) on delete restrict,
  service_account_subject_id text generated always as (case when subject_type = 'ServiceAccount' then subject_id end) stored references service_account (id) on delete restrict,
  requester_user_id          text not null references users (id) on delete restrict,
  --endregion subject

  --region request
  action             text        not null check (action in ('read', 'use')),
  reason             text,
  request_expires_at timestamptz not null,
  grant_expires_at   timestamptz,
  policy_revision    bigint,
  --endregion request

  --region decision
  --region include(state, Pending, Approved, Rejected, Cancelled, Expired)
  state text not null default 'Pending' check (state in ('Pending', 'Approved', 'Rejected', 'Cancelled', 'Expired')),
  --endregion
  reviewer_user_id   text        references users (id) on delete restrict,
  review_note        text,
  decided_at         timestamptz,
  grant_id           text        references entity_access_control (id) on delete restrict,
  --endregion decision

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

  check (num_nonnulls(user_subject_id, team_subject_id, service_account_subject_id) = 1),
  check (
    (state = 'Pending' and reviewer_user_id is null and decided_at is null and grant_id is null)
      or (state = 'Approved' and reviewer_user_id is not null and decided_at is not null and grant_id is not null)
      or (state = 'Rejected' and reviewer_user_id is not null and decided_at is not null and grant_id is null)
      or (state in ('Cancelled', 'Expired') and decided_at is not null and grant_id is null)
  )
);

create unique index if not exists access_request_pending_key
  on access_request (target_type, target_id, subject_type, subject_id, action)
  where state = 'Pending' and deleted_at is null;
