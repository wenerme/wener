-- Append-oriented wide table for WeCom messages (typically ingested from MsgAudit / 会话内容存档, Kf, or callback)
create table if not exists wecom_message
(
  --region include(id, prefix=wmsg, tid, eid)
  id  text primary key default gen_type_id('wmsg'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  --endregion

  --region identity
  corp_id           text        not null,
  source            text        not null default 'MsgAudit' check (btrim(source) <> ''), -- e.g. MsgAudit, Kf, Webhook
  source_scope      text        not null default 'Corp' check (source_scope ~ '^[^[:space:]]+$'), -- Corp is reserved for MsgAudit
  message_id        text        not null check (btrim(message_id) <> ''), -- WeCom msgid
  sequence          bigint, -- MsgAudit seq only
  message_at        timestamptz not null,
  action            text        not null, -- e.g. send, recall, switch
  type              text,                 -- WeCom msgtype: text, image, revoke, agree, voice, video, card, location, emotion, file, link, weapp, chatrecord, todo, vote, collect, redpacket, meeting, docmsg, markdown, news, calendar, mixed, meeting_voice_call, voip_doc_share, external_redpacket, sphfeed
  --endregion identity

  --region routing
  from_id           text,
  to_id             text,
  to_ids            text[]      not null default '{}',
  room_id           text,                 -- non-empty for group chats (wr...)
  chat_id           text generated always as (
                      case
                        when room_id is not null and room_id <> '' then room_id
                        when from_id is not null and to_id is not null then least(from_id, to_id) || '__' || greatest(from_id, to_id)
                      end
                    ) stored,
  --endregion routing

  --region content
  content           text,
  text              text,
  markdown          text,
  alt               text,
  revoke_message_id text,
  sdk_file_id       text,
  has_media         boolean     not null default false,
  media_count       int         not null default 0 check (media_count >= 0),
  filename          text,
  ext               text,
  size_bytes        bigint      check (size_bytes is null or size_bytes >= 0),
  md5               text,
  sha256            text,
  duration_sec      int         check (duration_sec is null or duration_sec >= 0),
  width             int         check (width is null or width >= 0),
  height            int         check (height is null or height >= 0),
  payload           jsonb,                -- extracted structured message body (link, location, red_packet, file, etc.)
  --endregion content

  --region crm_link
  user_id           text references users (id) on delete set null,
  crm_account_id    text references crm_account (id) on delete set null,
  crm_contact_id    text references crm_contact (id) on delete set null,
  --endregion crm_link

  --region include(fields, tags, metadata, raw)
  tags     text[] not null default '{}',
  metadata jsonb  not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, id),
  check ((source = 'MsgAudit') = (sequence is not null)),
  check ((source = 'MsgAudit') = (source_scope = 'Corp')),
  unique (tid, corp_id, source, source_scope, message_id),
  unique (tid, corp_id, sequence),
  unique (tid, corp_id, sequence, message_id),
  foreign key (tid, corp_id) references wecom_corp (tid, corp_id) on delete cascade
);
