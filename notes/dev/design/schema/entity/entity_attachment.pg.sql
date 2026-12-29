-- Attach an existing storage object without transferring ownership of the bytes.
create table if not exists entity_attachment
(
  --region include(id, prefix=entatt, tid)
  id  text primary key default gen_type_id('entatt'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region include(entity, required)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  case_id    text generated always as (case when entity_type = 'Case' then entity_id end) stored,
  project_id text generated always as (case when entity_type = 'Project' then entity_id end) stored,
  object_id  text not null references object_meta (id),
  role       text not null default 'Attachment' check (btrim(role) <> ''),
  title      text,
  --region include(order, default=0)
  display_order double precision not null default 0,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  check (btrim(entity_type) <> '' and btrim(entity_id) <> ''),
  foreign key (tid, project_id) references project (tid, id)
);

create unique index if not exists entity_attachment_active_key on entity_attachment (tid, entity_id, object_id, role)
  where deleted_at is null;
create index if not exists entity_attachment_target_idx on entity_attachment (tid, entity_id, display_order, id)
  where deleted_at is null;
create index if not exists entity_attachment_object_idx on entity_attachment (object_id);
