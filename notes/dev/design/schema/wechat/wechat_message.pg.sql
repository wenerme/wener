-- Append-oriented wide archive table for WeChat messages (immutable fact + denormalized snapshots)
create table if not exists wechat_message
(
  --region include(id, prefix=wxmsg, tid)
  id  text primary key default gen_type_id('wxmsg'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  --region location
  wechat_account_id      text        not null,
  wechat_conversation_id text        not null,
  conversation_type      text        check (conversation_type in ('Direct', 'Group', 'Official', 'System', 'Unknown')),
  conversation_name      text,
  source_conversation_id text        not null, -- talker wxid or xxx@chatroom
  source_message_id      text        not null check (source_message_id not in ('', '0') and source_message_id = btrim(source_message_id)), -- MsgSvrId or local: key
  local_id               bigint,               -- local SQLite row/localId from desktop/mobile backup
  sequence               bigint,               -- per-conversation chronological sequence
  --endregion location

  --region sender
  sender_contact_id      text,
  sender_wxid            text,
  sender_name            text,                 -- alias / handle snapshot
  sender_display_name    text,                 -- nickname / group nickname snapshot
  sender_remark_name     text,                 -- user remark snapshot at archive time
  sender_avatar_url      text,
  --endregion sender

  --region relation
  reply_to_message_id    text,
  reply_to_source_id     text,                 -- referenced MsgSvrId from <refermsg>
  reply_quote            text,
  forwarded_from         jsonb,                -- merged-forward / chat-history origin metadata
  --endregion relation

  --region content
  direction              text        not null default 'Unknown' check (direction in ('Inbound', 'Outbound', 'System', 'Unknown')),
  kind                   text        not null default 'Message' check (kind in ('Message', 'System', 'Notification')),
  type                   text        not null default 'Text', -- Text, Image, Voice, Video, File, Link, MiniProgram, Sticker, Location, ContactCard, RedPacket, Transfer, MergedForward, Recall, System, Unknown
  wx_type                int,                  -- raw WeChat integer message type (e.g. 1=text, 3=image, 34=voice, 43=video, 47=emoji, 49=appmsg, 10000=sys)
  wx_sub_type            int,                  -- raw WeChat AppMsg subType (e.g. 5=link, 6=file, 19=chatrecord, 33=miniprogram, 57=quote)
  text                   text,                 -- plain text / caption / rendered summary
  xml                    text,                 -- raw WeChat XML payload for rich/appmsg/sysmsg
  content                jsonb       not null default '[]'::jsonb, -- normalized structured parts
  message_at             timestamptz not null,
  recalled_at            timestamptz,
  --endregion content

  --region flags
  is_me                  boolean,                               -- null = unknown / unresolved
  mention_me             boolean,                               -- null = unknown / unsupported
  mention_all            boolean,                               -- null = unknown / unsupported
  mentions               text[]      not null default '{}',
  is_recalled            boolean     not null default false,
  has_media              boolean     not null default false,
  media_count            int         not null default 0 check (media_count >= 0),
  --endregion flags

  --region archive
  source                 text,                 -- import source, e.g. DesktopDb, MobileBackup, Export, Gateway
  --endregion archive

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, id),
  unique (tid, wechat_account_id, id),
  unique (tid, wechat_account_id, source_message_id),
  foreign key (tid, wechat_account_id) references wechat_account (tid, id) on delete cascade,
  foreign key (tid, wechat_account_id, wechat_conversation_id)
    references wechat_conversation (tid, wechat_account_id, id) on delete cascade,
  foreign key (tid, wechat_account_id, sender_contact_id) references wechat_contact (tid, wechat_account_id, id) on delete set null (sender_contact_id),
  foreign key (tid, wechat_account_id, reply_to_message_id) references wechat_message (tid, wechat_account_id, id) on delete set null (reply_to_message_id)
);
