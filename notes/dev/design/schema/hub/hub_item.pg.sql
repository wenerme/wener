-- Discoverable & shareable Hub entry referencing a source entity via (entity_type, entity_id)
create table if not exists hub_item
(
  --region include(id, prefix=hubi)
  id  text primary key default gen_type_id('hubi'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(fields, entity_type, entity_id)
  entity_type text not null,
  entity_id   text not null,
  --endregion
  entity_revision   bigint,

  --region include(fields, title, summary, description)
  title       text not null default '',
  summary     text,
  description text,
  --endregion
  cover_url         text,
  publisher_user_id text        references users (id),

  --region include(visibility)
  visibility text not null default 'Private' check (visibility in ('Private', 'Internal', 'Public')),
  --endregion

  --region include(state, Draft, Published, Archived)
  state text not null default 'Draft' check (state in ('Draft', 'Published', 'Archived')),
  --endregion
  published_at      timestamptz,

  --region include(fields, tags, revision, metadata)
  tags     text[] not null default '{}',
  revision bigint not null default 1,
  metadata jsonb  not null default '{}'::jsonb,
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

  unique (entity_type, entity_id)
);
