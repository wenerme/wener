-- Project identity is stable across path changes.
create table if not exists gitlab_project
(
  --region include(id, prefix=glprj, tid)
  id  text primary key default gen_type_id('glprj'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  gitlab_instance_id  text not null,
  rid                 text not null check (btrim(rid) <> ''),
  name                text,
  path_with_namespace text,
  description         text,
  web_url             text,
  visibility          text,
  archived            boolean,
  source_created_at   timestamptz,

  raw         jsonb not null,
  observed_at timestamptz not null,
  source_deleted    boolean not null default false,
  source_deleted_at timestamptz check (source_deleted or source_deleted_at is null),

  unique (tid, gitlab_instance_id, rid),
  foreign key (tid, gitlab_instance_id) references gitlab_instance (tid, id)
);
