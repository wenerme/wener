create table if not exists app_user_role
(
  user_id text not null references app_user (id) on delete cascade,
  role_id text not null references app_role (id) on delete cascade,
  primary key (user_id, role_id)
);
