-- Direct participation in one project, independent of ownership and ACL grants.
create table if not exists project_member
(
  --region include(id, prefix=prjmbr, tid)
  id  text primary key default gen_type_id('prjmbr'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  project_id         text not null,
  member_type        text not null check (member_type in ('User', 'Team', 'ServiceAccount')),
  member_id          text not null,
  user_id            text generated always as (case when member_type = 'User' then member_id end) stored references users (id),
  team_id            text generated always as (case when member_type = 'Team' then member_id end) stored references team (id),
  service_account_id text generated always as (case when member_type = 'ServiceAccount' then member_id end) stored references service_account (id),
  role               text not null default 'Member' check (role in ('Lead', 'Member')),
  joined_at          timestamptz not null default current_timestamp,
  left_at            timestamptz,

  --region include(audit, user, !delete)
  created_by_id text,
  updated_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  --endregion

  foreign key (tid, project_id) references project (tid, id),
  check (left_at >= joined_at)
);

create unique index if not exists project_member_active_key on project_member (tid, project_id, member_id) where left_at is null;
create index if not exists project_member_active_projects_idx on project_member (tid, member_id, project_id) where left_at is null;
