-- Description of an archival file (volume) or item, not stored file bytes.
create table if not exists edms_record
(
  --region include(id, prefix=edmsrec, tid, eid)
  id  text primary key default gen_type_id('edmsrec'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  --endregion

  --region classification
  catalog_id          text     not null,
  record_level        text     not null check (record_level in ('File', 'Item')),
  parent_id           text,
  parent_record_level text     generated always as (case when parent_id is not null then 'File'::text end) stored,
  reference_code      text     check (btrim(reference_code) <> ''), -- archival code, not the primary key
  fonds_code          text,
  category_code       text,
  year                smallint check (year between 1 and 9999),
  --endregion classification

  --region description
  title                   text  not null check (btrim(title) <> ''),
  summary                 text,
  responsible_party       text,
  document_number         text,
  date_text               text, -- date as described, including approximate or partial dates
  start_date              date,
  end_date                date,
  retention_period_code   text,
  security_classification text,
  storage_location_code   text,
  description_data        jsonb not null default '{}'::jsonb check (check_json_object(description_data)),
  --endregion description

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion
  access_status text not null default 'Unreviewed' check (access_status in ('Unreviewed', 'Open', 'Controlled', 'Deferred')),

  --region include(state, Draft, Filed, Withdrawn)
  state text not null default 'Draft' check (state in ('Draft', 'Filed', 'Withdrawn')),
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

  unique (tid, id),
  unique (tid, catalog_id, id, record_level),
  unique (tid, catalog_id, reference_code),
  unique (tid, eid),
  foreign key (tid, catalog_id) references edms_catalog (tid, id),
  foreign key (tid, catalog_id, parent_id, parent_record_level) references edms_record (tid, catalog_id, id, record_level),
  check (parent_id is null or record_level = 'Item'),
  check (state <> 'Filed' or reference_code is not null),
  check (end_date >= start_date)
);

create index if not exists edms_record_parent_idx on edms_record (tid, catalog_id, parent_id, id) where parent_id is not null;
create index if not exists edms_record_explorer_idx on edms_record (tid, catalog_id, fonds_code, category_code, year, id) where state = 'Filed' and deleted_at is null;
