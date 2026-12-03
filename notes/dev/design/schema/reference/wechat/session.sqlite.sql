-- WeChat 4.x (NT / WCDB) native SQLite schema reference: db_storage/session/session.db

create table if not exists SessionTable
(
  username                      text primary key,
  type                          integer,
  unread_count                  integer,
  unread_first_msg_srv_id       integer,
  unread_first_pat_msg_local_id integer,
  unread_first_pat_msg_sort_seq integer,
  is_hidden                     integer,
  summary                       text,
  draft                         text,
  status                        integer,
  last_timestamp                integer,
  sort_timestamp                integer,
  last_clear_unread_timestamp   integer,
  last_msg_locald_id            integer, -- note native typo: locald_id
  last_msg_type                 integer,
  last_msg_sub_type             integer,
  last_msg_sender               text,
  last_sender_display_name      text,
  last_msg_ext_type             integer
);

-- username_id maps to Name2Id.rowid in session.db
create table if not exists SessionUnreadListTable_1
(
  username_id integer,
  server_id   integer,
  create_time integer,
  local_id    integer
);

create table if not exists SessionUnreadStatTable_1
(
  username_id integer primary key,
  unread_stat integer
);

create table if not exists SessionDraft
(
  username   text primary key,
  window_id  integer,
  timestamp  integer,
  draft_data blob
);
