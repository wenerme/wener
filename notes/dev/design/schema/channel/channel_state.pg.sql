-- 1:1 runtime state & observed snapshot for a channel (isolates frequent heartbeats, cursors, and receiver leases from channel config)
create table if not exists channel_state
(
  --region include(id, prefix=chnst)
  id  text primary key default gen_type_id('chnst'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id         text        not null unique references channel (id) on delete cascade,

  --region connection
  connection_state   text        not null default 'Offline' check (connection_state in ('Offline', 'Connecting', 'Online', 'Degraded', 'Error')),
  lease_owner        text,       -- active receiver / worker instance holding this channel
  lease_expires_at   timestamptz,
  connected_at       timestamptz,
  last_seen_at       timestamptz,
  last_event_at      timestamptz,
  last_error_at      timestamptz,
  last_error_code    text,
  last_error_message text,
  --endregion connection

  --region snapshot
  cursor             jsonb       not null default '{}'::jsonb, -- receiver sync cursor / offset checkpoint
  snapshot           jsonb       not null default '{}'::jsonb, -- observed account profile, capabilities, and runtime snapshot
  --endregion snapshot

  --region include(fields, revision, metadata)
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp
  --endregion
);
