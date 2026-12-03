------------------------
-- next_sid - generate serial id
------------------------
create or replace function next_sid(seq_name text, tenant_id system_sequence.tid%TYPE = current_tenant_id())
  returns bigint
  language plpgsql
  volatile
as
$$
declare
  id system_sequence.seq%TYPE;
begin
  if seq_name is null then
    raise exception 'Empty sequence'
      using hint = 'check you table definition';
  end if;
  -- trigger less default computing
  update system_sequence
  set seq=seq + 1
  where tid = tenant_id
    and name = seq_name
  returning seq into id;
  if id is null
  then
    insert into system_sequence(tid, name, seq, uid, created_at, updated_at)
    values (tenant_id, seq_name, 1, gen_random_uuid(), now(), now())
    on conflict(tid,name) do update set (seq, updated_at)= (system_sequence.seq + 1, excluded.updated_at)
    returning seq into id;
  end if;

  return id;
end;
$$;
