-- Generic cross-domain link between two entities or from an entity to an external reference
create table if not exists entity_link
(
  --region include(id, prefix=entlnk, eid)
  id  text primary key default gen_type_id('entlnk'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region relation
  from_entity_type text    not null,
  from_entity_id   text    not null,
  from_role        text,
  relation         text    not null default 'related', -- related, parent, blocks, blocked_by, duplicate_of, ref
  to_entity_type   text,
  to_entity_id     text,
  to_role          text,
  target_ref       text,                               -- external URI / ref when linking outside local entities
  inferred         boolean not null default false,
  --endregion relation

  --region content
  title            text,
  description      text,
  --region include(fields, tags, notes, metadata)
  tags     text[] not null default '{}',
  notes    text,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion
  --endregion content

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

  unique (from_entity_type, from_entity_id, relation, to_entity_type, to_entity_id)
);
