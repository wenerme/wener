-- WeChat 4.x (NT / WCDB) native SQLite schema reference:
--   db_storage/general/general.db
--   db_storage/sns/sns.db
--   db_storage/favorite/favorite.db
--   db_storage/emoticon/emoticon.db

-- general.db: friend requests, red envelopes, transfers, recalls
create table if not exists FMessageTable
(
  user_name_           text,
  type_                integer,
  timestamp_           integer,
  encrypt_user_name_   text,
  content_             text,
  is_sender_           integer,
  ticket_              text,
  scene_               integer,
  fmessage_detail_buf_ blob,
  remark_              text,
  label_ids_           text
);

create table if not exists redEnvelopeTable
(
  message_server_id integer,
  session_name      text,
  sender_user_name  text,
  native_url        text,
  send_id           text,
  scene_id          integer,
  hb_status         integer,
  hb_type           integer,
  receive_status    integer
);

create table if not exists transferTable
(
  transfer_id              text,
  transcation_id           text, -- note native typo: transcation_id
  message_server_id        integer,
  second_message_server_id integer,
  session_name             text,
  pay_sub_type             integer,
  pay_receiver             text,
  pay_payer                text,
  begin_transfer_time      integer,
  last_modified_time       integer,
  invalid_time             integer,
  last_update_time         integer,
  delay_confirm_flag       integer,
  bubble_clicked_flag      integer
);

create table if not exists revokemessage
(
  to_user_name text,
  svr_id       integer,
  message_type integer,
  revoke_time  integer,
  content      text,
  at_user_list text
);

-- sns.db: Moments timeline & comments
create table if not exists SnsTimeLine
(
  tid           integer primary key,
  user_name     text,
  content       text,
  pack_info_buf blob
);

create table if not exists SnsMessage_tmp3
(
  local_id              integer primary key,
  create_time           integer,
  type                  integer,
  feed_id               integer,
  is_unread             integer,
  from_username         text,
  from_nickname         text,
  to_username           text,
  to_nickname           text,
  content               text,
  serialized_comment_buf blob,
  serialized_ref_buf    blob,
  comment_id            integer,
  client_id             text,
  comment64_id          integer,
  comment_flag          integer,
  del_status            integer,
  is_relative_me        integer
);

-- favorite.db: Saved favorites
create table if not exists fav_db_item
(
  local_id               integer primary key,
  server_id              integer,
  type                   integer,
  update_seq             integer,
  flag                   integer,
  update_time            integer,
  version                integer,
  content                text,
  source_id              text,
  sync_status            integer,
  upload_status          integer,
  fromusr                text,
  fromusr_id             integer,
  realchatname           text,
  realchatname_id        integer,
  ext_buf                blob,
  upload_error_code      integer,
  trans_res_status       integer,
  trans_res_error_code   integer
);

-- emoticon.db: Custom & store sticker metadata
create table if not exists kNonStoreEmoticonTable
(
  type        integer,
  md5         text primary key,
  caption     text,
  product_id  text,
  aes_key     text,
  thumb_url   text,
  tp_url      text,
  auth_key    text,
  cdn_url     text,
  extern_url  text,
  extern_md5  text,
  encrypt_url text,
  designer_id text,
  activity_id text
);

create table if not exists kStoreEmoticonPackageTable
(
  package_id_       text primary key,
  package_name_     text,
  payment_status_   integer,
  download_status_  integer,
  install_time_     integer,
  remove_time_      integer,
  sort_order_       integer,
  introduction_     text,
  full_description_ text,
  copyright_        text,
  author_           text,
  store_icon_url_   text,
  panel_url_        text
);
