create table if not exists tpl_ownable_resources
(
  like tpl_primary_resources,
  owner_id            text,
  owner_type          text,
  owner_uid           uuid,
  owner_user_id       text,
  owner_team_id       text,
  owner_department_id text,
  foreign key (tid, owner_user_id) references users (tid, id),
  foreign key (tid, owner_team_id) references teams (tid, id),
  foreign key (tid, owner_department_id) references departments (tid, id)
);

create index if not exists tpl_ownable_resources_tid_owner_id_idx on tpl_ownable_resources (tid, owner_id);
create index if not exists tpl_ownable_resources_tid_owner_uid_idx on tpl_ownable_resources (tid, owner_uid);
create index if not exists tpl_ownable_resources_tid_owner_user_id_idx on tpl_ownable_resources (tid, owner_user_id);
create index if not exists tpl_ownable_resources_tid_owner_team_id_idx on tpl_ownable_resources (tid, owner_team_id);
create index if not exists tpl_ownable_resources_tid_owner_department_id_idx on tpl_ownable_resources (tid, owner_department_id);
