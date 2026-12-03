create table if not exists users
(
  --region include(id, prefix=usr)
  id  text primary key default gen_type_id('usr'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  login             text        not null unique,
  display_name      text        not null,
  full_name         text,
  email             text        unique,
  email_verified_at timestamptz,
  phone             text,
  phone_verified_at timestamptz,
  avatar_url        text,
  locale            text        not null default 'zh-CN',
  timezone          text        not null default 'Asia/Shanghai',
  last_login_at     timestamptz,

  --region include(state, Active, Pending, Disabled, Archived, state_meta)
  state            text        not null default 'Active' check (state in ('Active', 'Pending', 'Disabled', 'Archived')),
  state_changed_at timestamptz not null default current_timestamp,
  state_reason     text,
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
