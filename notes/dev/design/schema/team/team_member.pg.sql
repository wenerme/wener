create table if not exists team_member
(
  --region include(id, prefix=tmbr, !uid)
  id text primary key default gen_type_id('tmbr'),
  --endregion

  team_id       text    not null references team (id) on delete cascade,
  --region include(user)
  user_id text not null references users (id) on delete cascade,
  --endregion
  role          text    not null default 'Member' check (role in ('Owner', 'Admin', 'Member')),
  display_name  text,
  display_order integer not null default 0,

  --region include(audit, user, !update, !delete)
  created_by_id text,
  created_at    timestamptz not null default current_timestamp,
  --endregion

  unique (team_id, user_id)
);
