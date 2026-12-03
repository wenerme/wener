-- WeChat 4.x (NT / WCDB) native SQLite schema reference: db_storage/message/message_<N>.db & biz_message_<N>.db
-- Note:
--   1. In live WeChat 4.x DBs, message tables are sharded per conversation as Msg_<md5(username)>.
--   2. SQLite declared types in WCDB are permissive; message_content / source may be zstd-compressed blobs
--      indicated by WCDB_CT_message_content / WCDB_CT_source.
--   3. real_sender_id joins against Name2Id.rowid in the same shard database.

-- Per-shard username <-> integer rowid lookup table
create table if not exists Name2Id
(
  user_name  text primary key,
  is_session integer
);

-- Representative sharded message table (actual name: Msg_<32-char lowercase md5 of talker username>)
create table if not exists Msg_00000000000000000000000000000000
(
  local_id                integer primary key,
  server_id               integer,
  local_type              integer, -- packed message type (and subtype in high bits / XML)
  sort_seq                integer, -- per-conversation ordering sequence
  real_sender_id          integer, -- references Name2Id.rowid in the same shard
  create_time             integer, -- unix timestamp (seconds)
  status                  integer,
  upload_status           integer,
  download_status         integer,
  server_seq              integer,
  origin_source           integer,
  source                  text,    -- XML source / provenance metadata (may be compressed)
  message_content         blob,    -- UTF-8 text, XML, or zstd-compressed payload
  compress_content        blob,    -- optional alternate compressed payload
  packed_info_data        blob,    -- protobuf / packed auxiliary metadata for rich messages & attachments
  WCDB_CT_message_content integer, -- WCDB compression type marker for message_content
  WCDB_CT_source          integer  -- WCDB compression type marker for source
);

create index if not exists Msg_00000000000000000000000000000000_SENDERID
  on Msg_00000000000000000000000000000000 (real_sender_id);
create index if not exists Msg_00000000000000000000000000000000_SERVERID
  on Msg_00000000000000000000000000000000 (server_id);
create index if not exists Msg_00000000000000000000000000000000_SORTSEQ
  on Msg_00000000000000000000000000000000 (sort_seq);
create index if not exists Msg_00000000000000000000000000000000_TYPE_SEQ
  on Msg_00000000000000000000000000000000 (local_type, sort_seq);
