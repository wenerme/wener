-- Per-channel inbound message sequence counter (separated from channel row to avoid revision CAS contention)
create table if not exists channel_message_seq
(
  channel_id text   primary key references channel (id) on delete cascade,
  last_seq   bigint not null default 0
);

create or replace function next_channel_message_sequence(in_channel_id text)
  returns bigint
  language sql
  volatile
as
$$
  insert into channel_message_seq (channel_id, last_seq)
  values (in_channel_id, 1)
  on conflict (channel_id) do update
    set last_seq = channel_message_seq.last_seq + 1
  returning last_seq;
$$;

create or replace function assign_channel_message_sequence_trg()
  returns trigger
  language plpgsql
as
$$
begin
  if new.channel_sequence is null and new.direction = 'Inbound' then
    new.channel_sequence := next_channel_message_sequence(new.channel_id);
  end if;
  return new;
end;
$$;
