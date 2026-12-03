create table if not exists hub_collection_item
(
  --region include(id, prefix=hubci, !uid)
  id text primary key default gen_type_id('hubci'),
  --endregion

  collection_id    text not null references hub_collection (id) on delete cascade,
  item_id          text not null references hub_item (id) on delete cascade,
  --region include(order, default=0)
  display_order double precision not null default 0,
  --endregion
  --region include(fields, notes)
  notes text,
  --endregion
  added_by_user_id text references users (id),

  --region include(fields, revision)
  revision bigint not null default 1,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (collection_id, item_id)
);
