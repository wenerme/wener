-- CRM activity record attached to a business entity
create table if not exists activity
(
  --region include(id, prefix=act, eid, vendor)
  id  text primary key default gen_type_id('act'),
  uid uuid not null default gen_random_uuid() unique,
  eid text unique,
  cid text,
  rid text,
  --endregion

  --region content
  subject              text        not null,
  description          text,
  content              text,
  type                 text        not null,
  --endregion content

  --region include(user, !required, on_delete='set null')
  user_id text references users (id) on delete set null,
  --endregion
  --region include(fields, notes)
  notes text,
  --endregion

  --region timing
  activity_time        timestamptz not null default current_timestamp,
  actual_start_time    timestamptz,
  actual_end_time      timestamptz,
  scheduled_start_time timestamptz,
  scheduled_end_time   timestamptz,
  --endregion timing

  --region relation
  activity_type        text,
  activity_id          text,
  note_id              text        generated always as (case when activity_type = 'Note' then activity_id end) stored references note (id),
  --endregion relation

  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
  --endregion

  --region include(state, Open, Completed, Cancelled, status, status_default=Open)
  state                text not null default 'Open' check (state in ('Open', 'Completed', 'Cancelled')),
  status               text not null default 'Open',
  status_reason        text,
  status_changed_at    timestamptz,
  status_changed_by_id text,
  --endregion

  --region include(audit, user)
  created_by_id text,
  updated_by_id text,
  deleted_by_id text,
  created_at    timestamptz not null default current_timestamp,
  updated_at    timestamptz not null default current_timestamp,
  deleted_at    timestamptz,
  --endregion

  --region include(meta)
  attributes jsonb not null default '{}'::jsonb,
  properties jsonb not null default '{}'::jsonb,
  extensions jsonb not null default '{}'::jsonb,
  --endregion

  --region include(constraints, vendor)
  unique (cid, rid)
  --endregion
);
