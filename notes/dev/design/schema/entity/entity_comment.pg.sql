-- Internal collaboration comment attached to any business entity; supports threaded replies via parent_id
create table if not exists entity_comment
(
  --region include(id, prefix=entcm, eid)
  id  text primary key default gen_type_id('entcm'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region relation
  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  parent_id      text references entity_comment (id),
  author_user_id text not null references users (id) on delete restrict,
  --endregion relation

  --region content
  body           text not null,
  markdown       text,
  content        jsonb,
  --endregion content

  --region include(state, Active, Hidden, Deleted)
  state text not null default 'Active' check (state in ('Active', 'Hidden', 'Deleted')),
  --endregion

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
  deleted_at    timestamptz
  --endregion
);
