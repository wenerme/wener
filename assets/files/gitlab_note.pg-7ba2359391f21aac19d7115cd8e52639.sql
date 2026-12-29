-- Issue and merge request notes, including system notes returned by the API.
create table if not exists gitlab_note
(
  --region include(id, prefix=glnote, tid)
  id  text primary key default gen_type_id('glnote'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  gitlab_instance_id text not null,
  rid               text not null check (btrim(rid) <> ''),
  project_rid       text,
  noteable_type     text not null check (noteable_type in ('Issue', 'MergeRequest')),
  noteable_rid      text,
  noteable_iid      bigint,
  author_rid        text,
  body              text,
  system            boolean,
  internal          boolean,
  confidential      boolean,
  source_created_at timestamptz,
  source_updated_at timestamptz,

  raw         jsonb not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, gitlab_instance_id, rid),
  foreign key (tid, gitlab_instance_id) references gitlab_instance (tid, id)
);

create index if not exists gitlab_note_noteable_idx on gitlab_note (tid, gitlab_instance_id, noteable_type, noteable_rid);
create index if not exists gitlab_note_noteable_iid_idx on gitlab_note (tid, gitlab_instance_id, project_rid, noteable_type, noteable_iid);
