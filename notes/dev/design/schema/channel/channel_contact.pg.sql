create table if not exists channel_contact
(
  --region include(id, prefix=chct)
  id  text primary key default gen_type_id('chct'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  channel_id            text        not null references channel (id),
  external_id           text        not null,
  type                  text        not null default 'User' check (type in ('User', 'Bot', 'Service', 'Unknown')),
  display_name          text        not null default '',
  display_name_override text,
  username              text,
  avatar_url            text,

  --region include(state, Active, Blocked, Deleted, Unknown)
  state text not null default 'Active' check (state in ('Active', 'Blocked', 'Deleted', 'Unknown')),
  --endregion
  first_seen_at         timestamptz not null default current_timestamp,
  last_seen_at          timestamptz not null default current_timestamp,

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  unique (channel_id, external_id)
);
