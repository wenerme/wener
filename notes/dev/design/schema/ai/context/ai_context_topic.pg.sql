-- Cross-thread thematic aggregation inside an ai_context
create table if not exists ai_context_topic
(
  --region include(id, prefix=aicxt, tid)
  id  text primary key default gen_type_id('aicxt'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  context_id       text        not null,

  --region include(fields, title, summary, description, tags)
  title       text   not null default '',
  summary     text,
  description text,
  tags        text[] not null default '{}',
  --endregion

  --region include(state, Active, Resolved, Archived)
  state text not null default 'Active' check (state in ('Active', 'Resolved', 'Archived')),
  --endregion
  --region include(order, pinned)
  display_order double precision not null default nextval('entity_display_order_seq'),
  pinned_at     timestamptz,
  --endregion

  ai               jsonb       not null default '{}'::jsonb check (check_json_object(ai)), -- grouping provenance (model, version, at)
  last_activity_at timestamptz,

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

  foreign key (tid, context_id) references ai_context (tid, id) on delete cascade,
  unique (tid, context_id, id)
);

create index if not exists ai_context_topic_activity_idx
  on ai_context_topic (tid, context_id, state, pinned_at desc nulls last, last_activity_at desc nulls last)
  where deleted_at is null;
