create table if not exists service
(
  --region include(id, prefix=svc)
  id  text primary key default gen_type_id('svc'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  key              text    unique,
  title            text,
  summary          text,
  description      text,

  type             text    not null,
  readonly         boolean not null default false,
  config           jsonb   not null default '{}'::jsonb,
  secrets          jsonb   not null default '{}'::jsonb,
  credential_scope text,

  --region include(visibility, default=Public, sensitivity)
  visibility  text not null default 'Public' check (visibility in ('Private', 'Internal', 'Public')),
  sensitivity text not null default 'Internal' check (sensitivity in ('Public', 'Internal', 'Confidential', 'Restricted')),
  --endregion

  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
  --endregion

  --region include(fields, managed_by, revision, metadata)
  managed_by text,
  revision   bigint not null default 1,
  metadata   jsonb  not null default '{}'::jsonb,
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
