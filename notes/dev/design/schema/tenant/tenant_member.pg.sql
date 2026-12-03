-- Membership binding a global user identity (users) to a tenant
create table if not exists tenant_member
(
  --region include(id, prefix=tenmbr, tid)
  id  text primary key default gen_type_id('tenmbr'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region include(user, on_delete=restrict)
  user_id text not null references users (id) on delete restrict,
  --endregion

  --region profile
  role      text        not null default 'Member' check (role in ('Owner', 'Admin', 'Member')),
  title     text,
  joined_at timestamptz not null default current_timestamp,
  --endregion profile

  --region include(state, Active, Disabled, Removed, state_meta)
  state            text        not null default 'Active' check (state in ('Active', 'Disabled', 'Removed')),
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
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  unique (tid, user_id)
);
