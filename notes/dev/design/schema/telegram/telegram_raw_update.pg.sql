-- Append-only raw Telegram update / journal inbox (Bot API Update or MTProto Update envelope)
create table if not exists telegram_raw_update
(
  --region include(id, prefix=tgupd, tid)
  id  text primary key default gen_type_id('tgupd'),
  uid uuid not null default gen_random_uuid() unique,
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  telegram_account_id text        not null,
  telegram_chat_id    text,
  update_id           text        not null, -- Bot API update_id or synthetic MTProto update key
  event_kind          text        not null, -- e.g. Message, EditedMessage, DeletedMessage, CallbackQuery, ChatMember, Reaction
  source_message_id   bigint,
  dedupe_key          text        not null check (btrim(dedupe_key) <> ''), -- includes stream identity within the account
  occurred_at         timestamptz,
  received_at         timestamptz not null default current_timestamp,
  raw                 jsonb       not null, -- lossless upstream update envelope

  --region include(fields, metadata)
  metadata jsonb not null default '{}'::jsonb,
  --endregion

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, telegram_account_id, dedupe_key),
  foreign key (tid, telegram_account_id) references telegram_account (tid, id) on delete cascade,
  foreign key (tid, telegram_account_id, telegram_chat_id) references telegram_chat (tid, telegram_account_id, id) on delete set null (telegram_chat_id)
);
