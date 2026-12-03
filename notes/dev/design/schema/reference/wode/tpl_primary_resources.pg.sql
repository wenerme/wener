create table if not exists tpl_primary_resources
(
  like tpl_base_resources including all,
  created_by_user_id text default current_user_id(),
  updated_by_user_id text default current_user_id(),
  deleted_by_user_id text,
  extensions         jsonb, -- 仅服务端可见
  properties         jsonb, -- 服务端 写，客户端 读
  attributes         jsonb, -- 客户端 读写
  foreign key (tid, created_by_user_id) references users (tid, id),
  foreign key (tid, updated_by_user_id) references users (tid, id),
  foreign key (tid, deleted_by_user_id) references users (tid, id)
);

create index if not exists tpl_primary_resources_tid_created_at_idx on tpl_primary_resources (tid, created_by_user_id);
create index if not exists tpl_primary_resources_tid_updated_at_idx on tpl_primary_resources (tid, updated_by_user_id);
create index if not exists tpl_primary_resources_tid_deleted_at_idx on tpl_primary_resources (tid, deleted_by_user_id);

comment on column tpl_primary_resources.created_by_user_id is 'Created By User ID';
comment on column tpl_primary_resources.updated_by_user_id is 'Updated By User ID';
comment on column tpl_primary_resources.deleted_by_user_id is 'Deleted By User ID';
comment on column tpl_primary_resources.extensions is 'Server Extensions';
comment on column tpl_primary_resources.properties is 'Extra Properties';
comment on column tpl_primary_resources.attributes is 'Entity Attributes';
