-- One source and filter policy routed to one destination
create table if not exists event_subscription
(
  --region include(id, prefix=evsub, tid)
  id  text primary key default gen_type_id('evsub'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region include(owner, required)
  owner_type text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text not null,
  --endregion
  source_type    text  not null, -- module-defined subscribable object type
  source_id      text  not null,
  event_type     text  not null, -- CloudEvents type emitted by the source
  filter         jsonb not null default '{}'::jsonb check (check_json_object(filter)), -- structured predicate (MongoDB-style document query)
  decision       text  check (decision is null or length(btrim(decision)) > 0),      -- optional natural-language predicate evaluated by a decision model
  target_type    text  not null, -- module-defined publishable object type
  target_id      text  not null,
  target_options jsonb not null default '{}'::jsonb check (check_json_object(target_options)),

  --region include(state, Active, Paused, Archived)
  state text not null default 'Active' check (state in ('Active', 'Paused', 'Archived')),
  --endregion
  --region include(fields, revision)
  revision bigint not null default 1,
  --endregion
  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  unique (tid, id)
);

create index if not exists event_subscription_active_source
  on event_subscription (tid, source_type, source_id, event_type) where state = 'Active' and deleted_at is null;
