-- WeCom application / agent configuration (self-built app, contact sync, customer contact, msg archive)
create table if not exists wecom_client_agent
(
  --region include(id, prefix=wagt, tid, eid)
  id  text primary key default gen_type_id('wagt'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  --endregion

  corp_id      text   not null,
  agent_id     text,            -- WeCom AgentId (numeric string or built-in app key such as external_contact / msgaudit)
  type         text   not null default 'App' check (type in ('App', 'Contact', 'ExternalContact', 'MsgAudit', 'Kf', 'Webhook', 'Suite')),
  display_name text,
  full_name    text,
  proxy_url    text,
  ips          text[] not null default '{}',
  config       jsonb  not null default '{}'::jsonb, -- non-secret integration config (credentials stay in secret broker / encrypted store)

  --region include(state, Active, Disabled, Archived)
  state text not null default 'Active' check (state in ('Active', 'Disabled', 'Archived')),
  --endregion

  --region include(fields, tags, notes, metadata)
  tags     text[] not null default '{}',
  notes    text,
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

  unique (tid, id),
  foreign key (tid, corp_id) references wecom_corp (tid, corp_id) on delete cascade
);
