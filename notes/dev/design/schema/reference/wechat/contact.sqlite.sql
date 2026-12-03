-- WeChat 4.x (NT / WCDB) native SQLite schema reference: db_storage/contact/contact.db

create table if not exists contact
(
  id                     integer primary key,
  username               text unique,
  local_type             integer,
  alias                  text,
  encrypt_username       text,
  flag                   integer,
  delete_flag            integer,
  verify_flag            integer,
  remark                 text,
  remark_quan_pin        text,
  remark_pin_yin_initial text,
  nick_name              text,
  pin_yin_initial        text,
  quan_pin               text,
  big_head_url           text,
  small_head_url         text,
  head_img_md5           text,
  chat_room_notify       integer,
  is_in_chat_room        integer,
  description            text,
  extra_buffer           blob,    -- protobuf ContactExtData or OpenIM extension payload
  chat_room_type         integer
);

-- Same 22-column layout as contact, for non-friend / stranger contacts
create table if not exists stranger
(
  id                     integer primary key,
  username               text unique,
  local_type             integer,
  alias                  text,
  encrypt_username       text,
  flag                   integer,
  delete_flag            integer,
  verify_flag            integer,
  remark                 text,
  remark_quan_pin        text,
  remark_pin_yin_initial text,
  nick_name              text,
  pin_yin_initial        text,
  quan_pin               text,
  big_head_url           text,
  small_head_url         text,
  head_img_md5           text,
  chat_room_notify       integer,
  is_in_chat_room        integer,
  description            text,
  extra_buffer           blob,
  chat_room_type         integer
);

create table if not exists chat_room
(
  id         integer primary key,
  username   text unique, -- xxx@chatroom
  owner      text,
  ext_buffer blob         -- protobuf member list & room metadata
);

create table if not exists chatroom_member
(
  room_id   integer,
  member_id integer
);

create table if not exists chat_room_info_detail
(
  room_id_                  integer primary key,
  username_                 text,
  announcement_             text,
  announcement_editor_      text,
  announcement_publish_time_ integer,
  chat_room_status_         integer,
  xml_announcement_         text,
  ext_buffer_               blob
);

create table if not exists contact_label
(
  label_id_   integer primary key,
  label_name_ text,
  sort_order_ integer
);

create table if not exists biz_info
(
  id            integer primary key,
  username      text unique,
  type          integer,
  accept_type   integer,
  child_type    integer,
  version       integer,
  external_info text, -- JSON payload
  brand_info    text,
  brand_icon_url text,
  brand_list    text,
  brand_flag    integer,
  belong        text,
  ext_buffer    blob,
  home_url      text,
  sync_version  integer
);

create table if not exists ticket_info
(
  id     integer primary key,
  ticket text
);
