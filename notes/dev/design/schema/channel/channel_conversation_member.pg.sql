create table if not exists channel_conversation_member
(
  --region include(id, prefix=chcm)
  id  text primary key default gen_type_id('chcm'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  conversation_id       text        not null references channel_conversation (id) on delete cascade,
  contact_id            text        not null references channel_contact (id),
  role                  text        not null default 'Member' check (role in ('Owner', 'Admin', 'Member', 'Bot', 'Unknown')),
  --region include(state, Active, Left, Removed, Unknown)
  state text not null default 'Active' check (state in ('Active', 'Left', 'Removed', 'Unknown')),
  --endregion
  display_name          text,
  display_name_override text,
  joined_at             timestamptz,
  left_at               timestamptz,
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

  unique (conversation_id, contact_id)
);
