-- Free-form note attached via activity or directly referenced
create table if not exists note
(
  --region include(id, prefix=note, eid, vendor)
  id  text primary key default gen_type_id('note'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  markdown text,
  content  jsonb,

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

  --region include(constraints, vendor)
  unique (cid, rid)
  --endregion
);
