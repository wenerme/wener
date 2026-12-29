-- Business timeline, one entry per operation on a target entity.
create table if not exists entity_activity
(
  --region include(id, prefix=entact, tid, !uid)
  id  text primary key default gen_type_id('entact'),
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region include(entity, required)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  case_id         text generated always as (case when entity_type = 'Case' then entity_id end) stored,
  actor_id        text not null check (btrim(actor_id) <> ''),
  action          text not null check (btrim(action) <> ''), -- Assigned, Closed, Reopened, Commented, ...
  occurred_at     timestamptz not null default current_timestamp,
  summary         text,
  body            text check (btrim(body) <> ''),
  data            jsonb not null default '{}'::jsonb check (check_json_object(data)),
  entity_revision bigint, -- resulting version, even without a snapshot
  revision_id     text,
  comment_id      text,

  --region include(idempotency)
  idempotency_key text,
  --endregion
  request_sha256 text check (request_sha256 collate "C" ~ '^[0-9a-f]{64}$'),

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  check (revision_id is null or entity_revision is not null),
  foreign key (entity_type, entity_id, entity_revision, revision_id)
    references entity_revision (entity_type, entity_id, entity_revision, id),
  foreign key (tid, entity_type, entity_id, comment_id)
    references entity_comment (tid, entity_type, entity_id, id) on delete set null (comment_id),
  unique (tid, actor_id, idempotency_key),
  check (btrim(idempotency_key) <> ''),
  check ((idempotency_key is null) = (request_sha256 is null)),
  check (action <> 'Note' or body is not null),
  check (entity_type <> 'Case' or
         (case when action in ('Note', 'Commented') then entity_revision is null else entity_revision is not null and entity_revision > 0 end))
);

create unique index if not exists entity_activity_case_revision_key on entity_activity (tid, case_id, entity_revision)
  where case_id is not null and entity_revision is not null;
create index if not exists entity_activity_timeline_idx on entity_activity (tid, entity_id, occurred_at desc, id desc);
create index if not exists entity_activity_comment_idx on entity_activity (comment_id) where comment_id is not null;
