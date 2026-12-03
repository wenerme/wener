create table if not exists hub_reaction
(
  --region include(id, prefix=hubrx, !uid)
  id text primary key default gen_type_id('hubrx'),
  --endregion

  --region include(user)
  user_id text not null references users (id) on delete cascade,
  --endregion
  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  kind text not null, -- like, useful, insightful, ...

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (user_id, entity_type, entity_id, kind)
);
