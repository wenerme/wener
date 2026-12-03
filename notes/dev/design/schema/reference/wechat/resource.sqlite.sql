-- WeChat 4.x (NT / WCDB) native SQLite schema reference:
--   db_storage/message/message_resource.db
--   db_storage/message/media_<N>.db
--   db_storage/hardlink/hardlink.db
--   db_storage/head_image/head_image.db

-- message_resource.db
create table if not exists MessageResourceInfo
(
  message_id            integer primary key,
  chat_id               integer, -- references ChatName2Id.rowid
  sender_id             integer, -- references SenderName2Id.rowid
  message_local_type    integer,
  message_create_time   integer,
  message_local_id      integer,
  message_svr_id        integer,
  message_origin_source integer,
  packed_info           blob
);

create table if not exists MessageResourceDetail
(
  resource_id integer primary key,
  message_id  integer,
  type        integer,
  size        integer,
  create_time integer,
  access_time integer,
  status      integer,
  data_index  integer,
  packed_info blob
);

create table if not exists ChatName2Id
(
  user_name   text primary key,
  update_time integer
);

create table if not exists SenderName2Id
(
  user_name   text primary key,
  update_time integer
);

-- media_<N>.db (SILK voice payload store)
create table if not exists VoiceInfo
(
  chat_name_id integer,
  create_time  integer,
  local_id     integer,
  svr_id       integer,
  voice_data   blob, -- Tencent SILK audio bytes
  data_index   integer
);

-- hardlink.db (MD5 -> account-local file path index; same shape for image/video/file)
create table if not exists image_hardlink_info_v4
(
  md5_hash     integer,
  md5          text,
  type         integer,
  file_name    text,
  file_size    integer,
  modify_time  integer,
  dir1         integer,
  dir2         integer,
  extra_buffer blob
);

create table if not exists video_hardlink_info_v4
(
  md5_hash     integer,
  md5          text,
  type         integer,
  file_name    text,
  file_size    integer,
  modify_time  integer,
  dir1         integer,
  dir2         integer,
  extra_buffer blob
);

create table if not exists file_hardlink_info_v4
(
  md5_hash     integer,
  md5          text,
  type         integer,
  file_name    text,
  file_size    integer,
  modify_time  integer,
  dir1         integer,
  dir2         integer,
  extra_buffer blob
);

-- head_image.db
create table if not exists head_image
(
  username     text primary key,
  md5          text,
  image_buffer blob, -- raw JPEG/PNG bytes
  update_time  integer
);
