-- Append-only WeCom event inbox (webhook callbacks and sync events; raw XML/JSON preserved for replay)
create table if not exists wecom_event
(
  --region include(id, prefix=wevt, tid, eid)
  id  text primary key default gen_type_id('wevt'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  eid text,
  --endregion

  corp_id        text        not null,
  agent_id       text,
  url            text,
  query          jsonb       not null default '{}'::jsonb,
  headers        jsonb       not null default '{}'::jsonb,
  to_user_name   text,
  from_user_name text,
  message_type   text,
  event_type     text,
  change_type    text,
  event_at       timestamptz,
  client_ip      text,
  content        text,       -- decrypted raw XML/text body
  payload        jsonb       not null default '{}'::jsonb,

  --region include(fields, metadata, raw)
  metadata jsonb not null default '{}'::jsonb,
  raw      jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp
  --endregion
);
