-- Comments on supported entities, with replies scoped to the same target
create table if not exists entity_comment
(
  --region include(id, prefix=entcm, eid)
  id  text primary key default gen_type_id('entcm'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  --endregion

  --region relation
  --region include(entity, required, HubItem)
  entity_type text not null check (entity_type in ('HubItem')),
  entity_id   text not null,
  --endregion
  hub_item_id    text generated always as (case when entity_type = 'HubItem' then entity_id end) stored,
  parent_id      text,
  author_user_id text not null references users (id) on delete restrict,
  --endregion relation

  --region content include(content, required)
  format   text not null default 'PlainText',
  text     text,
  markdown text,
  html     text,
  content  jsonb,
  check (text is not null or markdown is not null or html is not null or content is not null),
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
  deleted_at    timestamptz,
  --endregion

  -- The composite key lets the reply FK enforce the same target for parent and child.
  unique (entity_type, entity_id, id),
  foreign key (entity_type, entity_id, parent_id) references entity_comment (entity_type, entity_id, id)
);

create index if not exists entity_comment_hub_item_idx on entity_comment (hub_item_id) where hub_item_id is not null;
