-- Link an archival description to a separately stored electronic file.
create table if not exists edms_record_file
(
  --region include(id, prefix=edmsfile, tid)
  id  text primary key default gen_type_id('edmsfile'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  record_id  text not null,
  object_id  text not null references object_meta (id),
  role       text not null default 'Original' check (role in ('Original', 'AccessCopy', 'Attachment')),
  title      text,
  --region include(order, default=0)
  display_order double precision not null default 0,
  --endregion

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  unique (tid, record_id, object_id, role),
  foreign key (tid, record_id) references edms_record (tid, id) on delete cascade
);

create index if not exists edms_record_file_object_idx on edms_record_file (object_id);
