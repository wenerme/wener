-- Object storage metadata; storage_key is resolved server-side
create table if not exists object_meta
(
  --region include(id, prefix=objm)
  id  text primary key default gen_type_id('objm'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  namespace   text        not null,
  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
  --endregion

  filename    text        not null,
  extension   text,
  mime_type   text        not null default 'application/octet-stream',
  purpose     text,
  storage_key text        not null unique,
  size_bytes  bigint      not null,
  sha256      text,

  --region include(status, Uploading, Processed, Deleting, Failed)
  status text not null default 'Uploading' check (status in ('Uploading', 'Processed', 'Deleting', 'Failed')),
  --endregion
  expires_at  timestamptz,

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
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
