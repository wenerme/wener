-- Immutable edit / observation history for a telegram_message (preserves pre-edit text, entities, and raw payload)
create table if not exists telegram_message_revision
(
  --region include(id, prefix=tgmrev, tid)
  id  text primary key default gen_type_id('tgmrev'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_message_id text        not null,
  revision_number     int         not null check (revision_number >= 1),
  event_kind          text        not null default 'Message' check (event_kind in ('Message', 'EditedMessage', 'DeletedMessage')),
  text                text,
  entities            jsonb,
  edited_at           timestamptz,
  observed_at         timestamptz not null default current_timestamp,

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, id),
  unique (tid, telegram_message_id, id),
  unique (tid, telegram_message_id, revision_number),
  foreign key (tid, telegram_message_id) references telegram_message (tid, id) on delete cascade
);
