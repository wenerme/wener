-- Control-plane command queue for a device; tracks delivery lifecycle and device execution lifecycle separately
create table if not exists device_command
(
  --region include(id, prefix=devcmd)
  id  text primary key default gen_type_id('devcmd'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region target
  device_id            text        not null references device (id),
  operation_id         text        not null unique,
  --region include(idempotency)
  idempotency_key text,
  --endregion
  association_epoch    bigint      not null check (association_epoch >= 0),
  sequence             bigint      not null check (sequence >= 0),
  type                 text        not null, -- e.g. ConfigSync, OtaUpdate, Exec, Reboot, UiAction
  --endregion target

  --region lifecycle
  delivery_status      text        not null default 'Pending' check (delivery_status in ('Pending', 'Claimed', 'Delivered', 'Failed', 'Expired', 'Cancelled')),
  execution_status     text        not null default 'Pending' check (execution_status in ('Pending', 'Running', 'Succeeded', 'Failed', 'Cancelled')),
  request              jsonb       not null default '{}'::jsonb,
  result               jsonb,
  delivery_error_code    text,
  delivery_error_type    text,
  delivery_error_message text,
  --region include(error)
  error_code    text,
  error_type    text,
  error_message text,
  --endregion
  --endregion lifecycle

  --region claim
  claim_owner          text,
  claim_token          text,
  claimed_at           timestamptz,
  claim_expires_at     timestamptz,
  attempt_count        bigint      not null default 0 check (attempt_count >= 0),
  max_attempts         bigint      not null default 3 check (max_attempts >= 1),
  last_attempt_at      timestamptz,
  next_attempt_at      timestamptz default current_timestamp,
  expires_at           timestamptz,
  --endregion claim

  --region timing
  requested_at         timestamptz not null default current_timestamp,
  delivered_at         timestamptz,
  execution_started_at timestamptz,
  execution_completed_at timestamptz,
  --endregion timing

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  unique (device_id, id),
  unique (device_id, association_epoch, sequence)
);

create unique index if not exists device_command_idempotency_key
  on device_command (device_id, idempotency_key)
  where idempotency_key is not null;
