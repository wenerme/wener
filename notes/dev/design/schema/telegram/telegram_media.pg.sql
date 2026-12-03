-- Telegram media attachment linked to a message (and optionally exact revision), retaining both file_unique_id and account-scoped file_id
create table if not exists telegram_media
(
  --region include(id, prefix=tgmed, tid)
  id  text primary key default gen_type_id('tgmed'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_message_id  text   not null,
  telegram_revision_id text,
  ordinal              int    not null default 0 check (ordinal >= 0),
  kind                 text   not null check (kind in ('Photo', 'Video', 'Audio', 'Voice', 'VideoNote', 'Document', 'Animation', 'Sticker', 'Thumb')),
  file_unique_id       text,  -- cross-bot stable Telegram file_unique_id
  file_id              text,  -- account/bot-scoped Telegram file_id
  file_name            text,
  mime_type            text,
  size_bytes           bigint check (size_bytes is null or size_bytes >= 0),
  width                int    check (width is null or width >= 0),
  height               int    check (height is null or height >= 0),
  duration_sec         int    check (duration_sec is null or duration_sec >= 0),
  sha256               text,
  storage_ref          text,  -- archived object storage URI / key once downloaded

  --region include(state, MetadataOnly, Archived, Failed, Deleted, default=MetadataOnly)
  state text not null default 'MetadataOnly' check (state in ('MetadataOnly', 'Archived', 'Failed', 'Deleted')),
  --endregion

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, telegram_message_id, ordinal),
  foreign key (tid, telegram_message_id) references telegram_message (tid, id) on delete cascade,
  foreign key (tid, telegram_message_id, telegram_revision_id) references telegram_message_revision (tid, telegram_message_id, id) on delete set null (telegram_revision_id)
);
