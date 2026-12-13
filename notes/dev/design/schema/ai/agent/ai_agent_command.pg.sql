-- Outbox commands dispatched to external running agent instances (e.g. pi processes)
create table if not exists ai_agent_command
(
  --region include(id, prefix=aiacmd)
  id  text primary key default gen_type_id('aiacmd'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  session_id       text        references ai_agent_session (id),
  target           jsonb       not null,
  expected         jsonb,

  actor_user_id    text        references users (id) on delete restrict,
  --region include(idempotency, required, unique)
  idempotency_key text not null unique,
  --endregion

  type             text        not null check (type in ('Send', 'Abort', 'Compact', 'Update', 'Shutdown')),
  delivery         text        check (delivery in ('FollowUp', 'Steer')),
  content          jsonb       not null default '{}'::jsonb,

  --region include(status, Queued, Dispatching, Held, Delivered, DeliveryUnknown, Failed, Cancelled, Expired, reason)
  status        text not null default 'Queued' check (status in ('Queued', 'Dispatching', 'Held', 'Delivered', 'DeliveryUnknown', 'Failed', 'Cancelled', 'Expired')),
  status_reason text,
  --endregion

  available_at     timestamptz not null default current_timestamp,
  expires_at       timestamptz,
  dispatched_at    timestamptz,
  completed_at     timestamptz,

  lease_owner      text,
  lease_expires_at timestamptz,

  result           jsonb       not null default '{}'::jsonb,

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (session_id, id)
);
