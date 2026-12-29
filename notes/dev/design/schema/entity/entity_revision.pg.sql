-- Append-only entity revision history with optional JSON snapshot
create table if not exists entity_revision
(
  --region include(id, prefix=entrev, !uid)
  id text primary key default gen_type_id('entrev'),
  --endregion

  --region include(entity, required)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  entity_revision bigint      not null,

  action          text        not null, -- Create, Update, Publish, Archive, Delete, Restore, Purge, Snapshot
  actor_user_id   text,
  reason          text,
  summary         text,
  occurred_at     timestamptz not null default current_timestamp,
  snapshot        jsonb,

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (entity_type, entity_id, entity_revision),
  unique (entity_type, entity_id, entity_revision, id)
);
