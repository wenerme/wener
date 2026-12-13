-- Media metadata and lazy binary cache index for channel messages (backed by IFileSystem: local host / S3 / etc.)
create table if not exists channel_media
(
  --region include(id, prefix=chmed)
  id  text primary key default gen_type_id('chmed'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region relation
  channel_id   text not null references channel (id),
  channel_type text,
  chat_id      text references channel_chat (id) on delete set null,
  message_id   text references channel_message (id) on delete set null,
  --endregion relation

  --region external
  external_message_id    text,          -- upstream message id required by providers like Feishu resources API
  external_media_id      text not null, -- upstream media key/id (e.g. Feishu image_key/file_key, Telegram file_id)
  external_resource_type text,          -- provider download qualifier (e.g. Feishu image | file)
  external_url           text,          -- optional upstream direct URL when provided
  --endregion external

  --region meta
  kind        text   not null default 'File' check (kind in ('Image', 'Video', 'Audio', 'Voice', 'File', 'Sticker', 'Thumbnail', 'Other')),
  filename    text,
  mime_type   text,
  extension   text,
  size_bytes  bigint,
  width       integer,
  height      integer,
  duration_ms integer,
  sha256      text, -- content digest computed on fetch for deduplication and HTTP ETag
  etag        text,
  --endregion meta

  --region cache
  cache_status       text not null default 'Pending' check (cache_status in ('Pending', 'Fetching', 'Cached', 'Failed', 'Expired', 'Evicted')),
  storage_backend    text, -- IFileSystem backend hint: host | s3 | minio | memory | webdav
  storage_key        text, -- POSIX logical path inside IFileSystem (e.g. /blobs/ab/cd/<sha256>.png)
  cached_at          timestamptz,
  last_accessed_at   timestamptz,
  expires_at         timestamptz,
  fetch_attempts     integer not null default 0,
  last_error_code    text,
  last_error_message text,
  --endregion cache

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  deleted_at timestamptz
  --endregion
);

create unique index if not exists idx_channel_media_external
  on channel_media (channel_id, coalesce(external_message_id, ''), external_media_id)
  where deleted_at is null;

create index if not exists idx_channel_media_message
  on channel_media (message_id)
  where deleted_at is null and message_id is not null;

create index if not exists idx_channel_media_chat_time
  on channel_media (chat_id, created_at desc)
  where deleted_at is null and chat_id is not null;

create index if not exists idx_channel_media_cache_lru
  on channel_media (cache_status, last_accessed_at)
  where deleted_at is null;

create index if not exists idx_channel_media_sha256
  on channel_media (sha256)
  where deleted_at is null and sha256 is not null;
