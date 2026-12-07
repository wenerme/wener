-- Messaging channel configuration, receiver policy, and observed runtime state
create table if not exists channel
(
  --region include(id, prefix=chn)
  id  text primary key default gen_type_id('chn'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(owner)
  owner_type text check (owner_type in ('User', 'Team', 'ServiceAccount')),
  owner_id   text,
  check ((owner_type is null) = (owner_id is null)),
  --endregion
  type                text        not null,
  --region include(fields, title)
  title text not null default '',
  --endregion
  external_account_id text,
  config              jsonb       not null default '{}'::jsonb,

  receiver_type       text        not null default 'None' check (receiver_type in ('Polling', 'Connection', 'Webhook', 'None')),
  --region include(state)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

  --region connection
  connection_state    text        not null default 'Offline' check (connection_state in ('Offline', 'Connecting', 'Online', 'Degraded', 'Error')),
  lease_owner         text,       -- receiver instance holding the lease
  lease_expires_at    timestamptz,
  connected_at        timestamptz,
  last_seen_at        timestamptz,
  last_event_at       timestamptz,
  last_error_at       timestamptz,
  last_error_code     text,
  last_error_message  text,
  --endregion connection

  --region snapshot
  runtime_revision    bigint      not null default 0, -- CAS revision for receiver state and snapshots
  cursor              jsonb       not null default '{}'::jsonb, -- receiver checkpoint
  snapshot            jsonb       not null default '{}'::jsonb, -- observed account profile and capabilities
  --endregion snapshot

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

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb
  --endregion
);
