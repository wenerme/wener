-- Append-only Hub activity feed
create table if not exists hub_activity
(
  --region include(id, prefix=huba, !uid)
  id text primary key default gen_type_id('huba'),
  --endregion

  --region include(idempotency, unique)
  idempotency_key text unique,
  --endregion
  actor_user_id   text        references users (id),
  action          text        not null, -- publish, update, star, react, collect, follow, share
  --region include(entity, required)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  occurred_at     timestamptz not null default current_timestamp,

  data            jsonb       not null default '{}'::jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb
  --endregion
);
