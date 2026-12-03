create table if not exists app_role_permission
(
  role_id       text not null references app_role (id) on delete cascade,
  permission_id text not null references app_permission (id) on delete cascade,
  primary key (role_id, permission_id)
);
