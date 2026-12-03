-- Append-only Hub activity feed
create table if not exists hub_activity
(
  --region include(id, prefix=huba, !uid)
  id text primary key default gen_type_id('huba'),
  --endregion

  idempotency_key text        unique,
  actor_user_id   text        references users (id),
  action          text        not null, -- publish, update, star, react, collect, follow, share
  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  occurred_at     timestamptz not null default current_timestamp,

  data            jsonb       not null default '{}'::jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb
  --endregion
);
