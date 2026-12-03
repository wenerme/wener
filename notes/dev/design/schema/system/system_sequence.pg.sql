create table if not exists system_sequence
(
  id   text   not null default gen_type_id('sysseq'),
  tid  text   not null default current_tenant_id() references tenant (id) on delete cascade,
  uid  uuid   not null default gen_random_uuid(),
  name text   not null,
  seq  bigint not null default 0,

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz,
  --endregion

  primary key (tid, id),
  unique (tid, uid),
  unique (tid, name)
);
