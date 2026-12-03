-- General-purpose persistent or TTL JSON KV scoped by (namespace, user_id); NULL user_id is system-level
create table if not exists key_value
(
  --region include(id, prefix=kv)
  id  text primary key default gen_type_id('kv'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  namespace  text        not null default 'default',
  --region include(user, !required)
  user_id text references users (id) on delete cascade,
  --endregion
  key        text        not null,
  value      jsonb       not null,
  expires_at timestamptz,

  --region include(fields, revision)
  revision bigint not null default 1,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique nulls not distinct (namespace, user_id, key)
);
