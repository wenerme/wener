-- One logical delivery, with a stable id across attempts
create table if not exists event_subscription_delivery
(
  --region include(id, prefix=evsdl, tid, !uid)
  id  text primary key default gen_type_id('evsdl'),
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region route
  subscription_id       text not null,
  subscription_revision bigint not null,
  --region include(owner, required)
  owner_type text not null check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text not null,
  --endregion
  target_type           text not null,
  target_id             text not null,
  target_options        jsonb not null default '{}'::jsonb check (check_json_object(target_options)),
  event                 jsonb not null check (check_json_object(event)), -- original CloudEvents envelope
  event_source          text generated always as (event ->> 'source') stored not null,
  event_id              text generated always as (event ->> 'id') stored not null,
  --endregion route

  --region decision
  decision               text        check (decision is null or length(btrim(decision)) > 0), -- frozen natural-language predicate
  decision_status        text        check (decision_status in ('Pending', 'Matched', 'Suppressed', 'Error')),
  decision_result        jsonb       check (check_json_object(decision_result)), -- {"reason"?: string, ...}
  decision_attempt_count integer     not null default 0 check (decision_attempt_count >= 0),
  decided_at             timestamptz,
  --endregion decision

  --region delivery
  --region include(status, Pending, Deciding, Ready, Delivering, Delivered, Suppressed, Failed)
  status text not null default 'Pending' check (status in ('Pending', 'Deciding', 'Ready', 'Delivering', 'Delivered', 'Suppressed', 'Failed')),
  --endregion
  attempt_count      integer     not null default 0 check (attempt_count >= 0),
  available_at       timestamptz not null default current_timestamp,
  lease_owner        text,
  lease_token        uuid,
  lease_expires_at   timestamptz,
  last_attempt_at    timestamptz,
  delivered_at       timestamptz,
  duration_ms        integer     check (duration_ms is null or duration_ms >= 0),
  result             jsonb       check (check_json_object(result)), -- target response summary (e.g. commandId or HTTP status/snippet)
  error_code         text,
  error_message      text,
  --endregion delivery

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  foreign key (tid, subscription_id) references event_subscription (tid, id),
  unique (tid, subscription_id, event_source, event_id),
  check ((decision is null) = (decision_status is null)),
  check ((status in ('Deciding', 'Delivering')) = (lease_token is not null) and (lease_token is null) = (lease_expires_at is null)),
  check (status not in ('Pending', 'Deciding') or decision is not null),
  check (status <> 'Suppressed' or decision_status is not distinct from 'Suppressed'),
  check (status not in ('Ready', 'Delivering', 'Delivered') or decision is null or decision_status = 'Matched'),
  check ((status = 'Delivered') = (delivered_at is not null))
);

create index if not exists event_subscription_delivery_pending
  on event_subscription_delivery (available_at) where status = 'Pending';

create index if not exists event_subscription_delivery_ready
  on event_subscription_delivery (target_type, available_at) where status = 'Ready';
