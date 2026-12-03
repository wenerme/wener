-- Archived media / file asset associated with a wechat_message
create table if not exists wechat_asset
(
  --region include(id, prefix=wxast, tid)
  id  text primary key default gen_type_id('wxast'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wechat_account_id text   not null,
  wechat_message_id text   not null,
  kind              text   not null check (kind in ('Image', 'Video', 'Voice', 'File', 'Sticker', 'Thumb')),
  display_name      text,
  mime_type         text,
  size_bytes        bigint check (size_bytes is null or size_bytes >= 0),
  sha256            text,
  md5               text,
  width             int    check (width is null or width >= 0),
  height            int    check (height is null or height >= 0),
  duration_ms       int    check (duration_ms is null or duration_ms >= 0),
  storage_ref       text,  -- object storage URI / key once archived
  source_path       text,  -- original local file / backup path for provenance

  --region include(state, MetadataOnly, Archived, Missing, Deleted, default=MetadataOnly)
  state text not null default 'MetadataOnly' check (state in ('MetadataOnly', 'Archived', 'Missing', 'Deleted')),
  --endregion

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, id),
  foreign key (tid, wechat_account_id) references wechat_account (tid, id) on delete cascade,
  foreign key (tid, wechat_message_id) references wechat_message (tid, id) on delete cascade
);
