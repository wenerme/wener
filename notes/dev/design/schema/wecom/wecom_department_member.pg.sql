-- Many-to-many membership between wecom_department and wecom_member
create table if not exists wecom_department_member
(
  --region include(id, prefix=wdmbr, tid)
  id  text primary key default gen_type_id('wdmbr'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  department_id text    not null,
  member_id     text    not null,
  is_leader     boolean not null default false,
  display_order bigint  not null default 0,

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, department_id, member_id),
  foreign key (tid, department_id) references wecom_department (tid, id) on delete cascade,
  foreign key (tid, member_id) references wecom_member (tid, id) on delete cascade
);
