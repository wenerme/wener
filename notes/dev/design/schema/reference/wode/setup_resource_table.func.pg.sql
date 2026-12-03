-----------------------
-- setup_resource_table
-----------------------
create or replace function setup_resource_table(in_table_name text, resource_name text,
                                                in_schema_name text = current_schema)
  returns void
  language plpgsql
  volatile
as
$func$
BEGIN
  raise notice 'setup resource table %s.%s',in_schema_name,in_table_name;

  -- RLS
  execute format('alter table %s.%s enable row level security', in_schema_name, in_table_name);
  execute format('alter table %s.%s force row level security', in_schema_name, in_table_name);
  execute format($$alter table %s.%s alter column sid set default next_sid('%s')$$,
                 in_schema_name, in_table_name, resource_name);

  if exists(select *
            from pg_catalog.pg_policies
            where (schemaname, tablename, policyname) = (in_schema_name, in_table_name, 'tid'))
  then
    raise notice 'policy "tid" for table "%s.%s" already exists', in_schema_name, in_table_name;
  else
    begin
      execute format($$create policy tid on %s.%s using (tid = current_tenant_id())$$, in_schema_name, in_table_name);
    exception
      when duplicate_object then
        raise notice 'policy "tid" for table "%s.%s" already exists', in_schema_name, in_table_name;
    end;
  end if;

  -- fkey
  -- tid_fkey
  begin
    execute format(
      $$alter table %s.%s add constraint %s_tid_fkey foreign key (tid) references system_tenants(tid) on delete cascade$$,
      in_schema_name, in_table_name, in_table_name
      );
  exception
    when duplicate_object then
      raise notice 'fkey "%s_tid_fkey" already exists', in_table_name;
  end;
  -- primary resource
  if (SELECT EXISTS(SELECT 1
                    FROM information_schema.columns
                    WHERE table_schema = in_schema_name
                      AND table_name = in_table_name
                      AND column_name = 'created_by_user_id')) then
    begin
      execute format(
        $$alter table %s.%s add constraint %s_tid_created_by_user_id_fkey foreign key (tid,created_by_user_id) references users(tid,id) on delete cascade$$,
        in_schema_name, in_table_name, in_table_name
        );
      execute format(
        $$alter table %s.%s add constraint %s_tid_updated_by_user_id_fkey foreign key (tid,updated_by_user_id) references users(tid,id) on delete cascade$$,
        in_schema_name, in_table_name, in_table_name
        );
      execute format(
        $$alter table %s.%s add constraint %s_tid_deleted_by_user_id_fkey foreign key (tid,deleted_by_user_id) references users(tid,id) on delete cascade$$,
        in_schema_name, in_table_name, in_table_name
        );
    exception
      when duplicate_object then
        raise notice 'fkey for "%s" primary already exists', in_table_name;
    end;
  end if;
  -- owner resource
  if (SELECT EXISTS(SELECT 1
                    FROM information_schema.columns
                    WHERE table_schema = in_schema_name
                      AND table_name = in_table_name
                      AND column_name = 'owner_id')) then
    begin
      execute format(
        $$alter table %s.%s add constraint %s_tid_owner_user_id_fkey foreign key (tid,owner_user_id) references users(tid,id) on delete cascade$$,
        in_schema_name, in_table_name, in_table_name
        );
      execute format(
        $$alter table %s.%s add constraint %s_tid_owner_team_id_fkey foreign key (tid,owner_team_id) references teams(tid,id) on delete cascade$$,
        in_schema_name, in_table_name, in_table_name
        );
      execute format(
        $$alter table %s.%s add constraint %s_tid_owner_department_id_fkey foreign key (tid,owner_department_id) references departments(tid,id) on delete cascade$$,
        in_schema_name, in_table_name, in_table_name
        );
    exception
      when duplicate_object then
        raise notice 'fkey for "%s" ownable already exists', in_table_name;
    end;
  end if;
END
$func$;

-----------------------
-- setup
-----------------------
grant select on table tpl_base_resources,tpl_primary_resources,tpl_ownable_resources to public;
