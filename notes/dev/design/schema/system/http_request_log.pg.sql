create table if not exists http_request_log
(
  --region include(id, prefix=hrl)
  id  text primary key default gen_type_id('hrl'),
  uid uuid not null default gen_random_uuid() unique,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  method           text    not null,
  origin           text    not null,
  pathname         text    not null,
  url              text    not null,
  query            jsonb   default '{}'::jsonb,
  request_headers  jsonb   default '{}'::jsonb,
  request_payload  jsonb,
  request_body     bytea,
  response_headers jsonb   default '{}'::jsonb,
  response_payload jsonb,
  response_body    bytea,

  -- Response
  content_type     text,
  content_length   int,
  ok               boolean,
  status_code      int,
  status_text      text,

  -- Misc
  duration         int,
  hit              int     not null default 0,
  attributes       jsonb   default '{}'::jsonb
);
