-- External or built-in messaging channel configuration and receiver policy (runtime state lives in 1:1 channel_state)
create table if not exists channel
(
  --region include(id, prefix=chn)
  id  text primary key default gen_type_id('chn'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(owner)
  owner_type text,
  owner_id   text,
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
