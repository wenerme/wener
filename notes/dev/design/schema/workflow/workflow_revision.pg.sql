-- Frozen source, bundle, and execution contract for a workflow entrypoint.
create table if not exists workflow_revision
(
  --region include(id, prefix=wfrev, tid)
  id  text primary key default gen_type_id('wfrev'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  workflow_id     text   not null,
  revision_number bigint not null check (revision_number > 0),

  --region source
  source_language text not null,
  source          text,
  source_ref      text, -- immutable source package reference
  source_sha256   text not null check (source_sha256 collate "C" ~ '^[0-9a-f]{64}$'),
  --endregion source

  --region executable
  entrypoint       text not null check (btrim(entrypoint) <> ''),
  bundle_format    text not null,
  bundle           text,
  bundle_ref       text, -- immutable package reference; not a mutable workspace path
  bundle_sha256    text not null check (bundle_sha256 collate "C" ~ '^[0-9a-f]{64}$'),
  compiler_version text,
  runtime_type     text not null,
  runtime_version  text not null,
  --endregion executable

  --region contract
  capability_manifest jsonb not null default '[]'::jsonb check (jsonb_typeof(capability_manifest) = 'array'),
  policy              jsonb not null default '{}'::jsonb check (check_json_object(policy)),
  input_schema        jsonb check (check_json_object(input_schema)),
  output_schema       jsonb check (check_json_object(output_schema)),
  --endregion contract

  --region publication
  --region include(state, Draft, Published, Superseded, Retired)
  state text not null default 'Draft' check (state in ('Draft', 'Published', 'Superseded', 'Retired')),
  --endregion
  published_at    timestamptz,
  published_by_id text,
  --endregion publication

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  unique (tid, workflow_id, id),
  unique (tid, workflow_id, revision_number),
  foreign key (tid, workflow_id) references workflow (tid, id),
  check (num_nonnulls(source, source_ref) = 1),
  check (num_nonnulls(bundle, bundle_ref) = 1),
  check ((state = 'Draft') = (published_at is null))
);

create unique index if not exists workflow_revision_published_key on workflow_revision (tid, workflow_id) where state = 'Published';
