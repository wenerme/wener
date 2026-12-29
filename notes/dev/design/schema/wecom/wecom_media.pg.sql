-- Media attachment associated with a wecom_message (e.g. extracted from MsgAudit sdk_file_id; 1:N for mixed / chatrecord)
create table if not exists wecom_media
(
  --region include(id, prefix=wmed, tid)
  id  text primary key default gen_type_id('wmed'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  corp_id       text        not null,
  message_id    text        not null,
  sequence      bigint      not null,
  ordinal       int         not null default 0 check (ordinal >= 0),
  message_at    timestamptz,
  sdk_file_id   text        not null,
  filename      text,
  ext           text,
  mime_type     text,
  size_bytes    bigint      check (size_bytes is null or size_bytes >= 0),
  md5           text,
  original_md5  text,
  sha256        text,
  width         int         check (width is null or width >= 0),
  height        int         check (height is null or height >= 0),
  duration_sec  int         check (duration_sec is null or duration_sec >= 0),
  storage_ref   text,

  --region include(state, Pending, Archived, Failed, Missing, default=Pending)
  state text not null default 'Pending' check (state in ('Pending', 'Archived', 'Failed', 'Missing')),
  --endregion

  --region include(fields, tags, metadata)
  tags     text[] not null default '{}',
  metadata jsonb  not null default '{}'::jsonb,
  --endregion

  --region include(audit, !delete)
  created_at timestamptz not null default current_timestamp,
  updated_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, corp_id, sequence, ordinal),
  foreign key (tid, corp_id, sequence, message_id) references wecom_message (tid, corp_id, sequence, message_id) on delete cascade
);
