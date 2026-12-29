-- Local backup keys remain valid after a message acquires its MsgSvrId.
create table if not exists wechat_message_local_key
(
  --region include(id, prefix=wxmlk, tid, !uid)
  id  text primary key default gen_type_id('wxmlk'),
  tid text not null default current_tenant_id() references tenant (id) on delete cascade,
  --endregion

  wechat_account_id text not null,
  wechat_message_id text not null,
  local_key         text not null check (local_key like 'local:_%' and local_key = btrim(local_key)),

  --region include(audit, !update, !delete)
  created_at timestamptz not null default current_timestamp,
  --endregion

  unique (tid, wechat_account_id, local_key),
  foreign key (tid, wechat_account_id, wechat_message_id)
    references wechat_message (tid, wechat_account_id, id) on delete cascade
);

create index if not exists wechat_message_local_key_message_idx
  on wechat_message_local_key (tid, wechat_account_id, wechat_message_id);

create or replace function register_wechat_message_local_key_trg()
  returns trigger
  language plpgsql
as $$
begin
  if tg_op = 'INSERT' then
    if new.source_message_id like 'local:%' then
      insert into wechat_message_local_key (tid, wechat_account_id, wechat_message_id, local_key)
      values (new.tid, new.wechat_account_id, new.id, new.source_message_id);
    end if;
  elsif new.source_message_id <> old.source_message_id then
    if old.source_message_id not like 'local:%' or new.source_message_id like 'local:%' then
      raise exception 'Only promotion from a local key to MsgSvrId is allowed';
    end if;
    perform 1 from wechat_message_local_key
      where tid = old.tid and wechat_account_id = old.wechat_account_id
        and wechat_message_id = old.id and local_key = old.source_message_id
      for key share;
    if not found then
      raise exception 'Backfill the local message key before promotion';
    end if;
  end if;
  return null;
end;
$$;

create or replace trigger trg_wechat_message_local_key
  after insert or update of source_message_id on wechat_message
  for each row execute function register_wechat_message_local_key_trg();
