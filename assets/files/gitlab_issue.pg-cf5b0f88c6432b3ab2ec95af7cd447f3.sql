-- Remote issue identity is distinct from its project-local iid.
create table if not exists gitlab_issue
(
  --region include(id, prefix=gliss, tid)
  id  text primary key default gen_type_id('gliss'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  gitlab_instance_id text not null,
  rid               text not null check (btrim(rid) <> ''),
  project_rid       text,
  iid               bigint,
  author_rid        text,
  title             text,
  description       text,
  state             text,
  confidential      boolean,
  web_url           text,
  source_created_at timestamptz,
  source_updated_at timestamptz,

  raw         jsonb not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, gitlab_instance_id, rid),
  foreign key (tid, gitlab_instance_id) references gitlab_instance (tid, id)
);

create index if not exists gitlab_issue_project_iid_idx on gitlab_issue (tid, gitlab_instance_id, project_rid, iid);
