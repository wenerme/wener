-- Role-to-permission RBAC association (revocation deletes the association row)
create table if not exists auth_role_permission
(
  role_id       text not null references auth_role (id) on delete cascade,
  permission_id text not null references auth_permission (id) on delete cascade,

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  primary key (role_id, permission_id)
);
