-- Generic cross-domain link between two entities or from an entity to an external reference
create table if not exists entity_link
(
  --region include(id, prefix=entlnk, tid, eid)
  id  text primary key default gen_type_id('entlnk'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  --endregion

  --region relation
  from_entity_type text    not null,
  from_entity_id   text    not null,
  from_role        text,
  relation         text    not null default 'Related' check (btrim(relation) <> ''),
  to_entity_type   text,
  to_entity_id     text,
  to_role          text,
  target_ref       text,                               -- external URI / ref when linking outside local entities
  inferred         boolean not null default false,
  from_case_id     text generated always as (case when from_entity_type = 'Case' then from_entity_id end) stored,
  to_case_id       text generated always as (case when to_entity_type = 'Case' then to_entity_id end) stored,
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

  unique (tid, eid),
  check (btrim(from_entity_type) <> '' and btrim(from_entity_id) <> ''),
  check (btrim(to_entity_type) <> '' and btrim(to_entity_id) <> '' and btrim(target_ref) <> ''),
  check ((to_entity_type is not null and to_entity_id is not null and target_ref is null)
      or (to_entity_type is null and to_entity_id is null and target_ref is not null)),
  check (from_case_id <> to_case_id)
);

create unique index if not exists entity_link_target_key
  on entity_link (tid, from_entity_id, relation, to_entity_id) where deleted_at is null and to_entity_id is not null;
create unique index if not exists entity_link_ref_key
  on entity_link (tid, from_entity_id, relation, target_ref) where deleted_at is null and target_ref is not null;
create index if not exists entity_link_backlink_idx
  on entity_link (tid, to_entity_id, relation) where deleted_at is null and to_entity_id is not null;
create index if not exists entity_link_ref_idx
  on entity_link (tid, target_ref) where deleted_at is null and target_ref is not null;
