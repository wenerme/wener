-- A merge request belongs to its target project, even for a fork.
create table if not exists gitlab_merge_request
(
  --region include(id, prefix=glmr, tid)
  id  text primary key default gen_type_id('glmr'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  gitlab_instance_id text not null,
  rid                text not null check (btrim(rid) <> ''),
  target_project_rid text, -- Owning project; scopes iid.
  source_project_rid text, -- Branch origin; may be a fork.
  iid                bigint,
  author_rid         text,
  title              text,
  description        text,
  state              text,
  source_branch      text,
  target_branch      text,
  web_url            text,
  source_created_at  timestamptz,
  source_updated_at  timestamptz,
  source_merged_at   timestamptz,

  raw         jsonb not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, gitlab_instance_id, rid),
  foreign key (tid, gitlab_instance_id) references gitlab_instance (tid, id)
);

create index if not exists gitlab_merge_request_target_iid_idx on gitlab_merge_request (tid, gitlab_instance_id, target_project_rid, iid);
create index if not exists gitlab_merge_request_source_idx on gitlab_merge_request (tid, gitlab_instance_id, source_project_rid);
