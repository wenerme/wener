create table if not exists hub_item_comment
(
  --region include(id, prefix=hubcm)
  id  text primary key default gen_type_id('hubcm'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  item_id        text not null references hub_item (id) on delete cascade,
  author_user_id text not null references users (id),
  parent_id      text references hub_item_comment (id),
  body           text not null,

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
