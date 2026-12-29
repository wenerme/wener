-- Comments on supported entities, with replies scoped to the same target
create table if not exists entity_comment
(
  --region include(id, prefix=entcm, tid, !tid_required, eid)
  id  text primary key default gen_type_id('entcm'),
  uid uuid not null default gen_random_uuid() unique,
  tid text references tenant (id) on delete cascade,
  eid text,
  --endregion

  --region relation
  --region include(entity, required, HubItem, Case, Project)
  entity_type text not null check (entity_type in ('HubItem', 'Case', 'Project')),
  entity_id   text not null,
  --endregion
  hub_item_id               text generated always as (case when entity_type = 'HubItem' then entity_id end) stored,
  case_id                   text generated always as (case when entity_type = 'Case' then entity_id end) stored,
  project_id                text generated always as (case when entity_type = 'Project' then entity_id end) stored,
  parent_id                 text,
  author_user_id            text references users (id) on delete restrict,
  author_service_account_id text references service_account (id) on delete restrict,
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

  check ((entity_type = 'HubItem') = (tid is null)),
  check (num_nonnulls(author_user_id, author_service_account_id) = 1),
  check (parent_id <> id),
  unique (tid, entity_type, entity_id, id),
  -- Global Hub replies must not bypass the FK through a null tenant key.
  unique (entity_type, entity_id, id),
  foreign key (entity_type, entity_id, parent_id) references entity_comment (entity_type, entity_id, id)
);

create unique index if not exists entity_comment_eid_key on entity_comment (tid, eid) nulls not distinct where eid is not null;
create index if not exists entity_comment_target_idx on entity_comment (tid, entity_id, created_at, id);
create index if not exists entity_comment_hub_item_idx on entity_comment (hub_item_id) where hub_item_id is not null;
