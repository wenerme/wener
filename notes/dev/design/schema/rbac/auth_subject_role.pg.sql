-- Polymorphic subject-to-role RBAC assignment (revocation deletes the association row)
create table if not exists auth_subject_role
(
  subject_type text not null check (subject_type in ('User', 'Team', 'ServiceAccount', 'Token')),
  subject_id   text not null,
  role_id      text not null references auth_role (id) on delete cascade,

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  primary key (subject_type, subject_id, role_id)
);
