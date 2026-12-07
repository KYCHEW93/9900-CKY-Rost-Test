-- Run ONCE after migration_v6.sql.
-- 1) new role "locum" (part-timer: same rights as employee, but never auto-assigned by Generate draft)
do $$ declare c text; begin
  for c in select conname from pg_constraint where conrelid='sched_employees'::regclass and contype='c' and pg_get_constraintdef(oid) ilike '%role%' loop
    execute format('alter table sched_employees drop constraint %I', c);
  end loop; end $$;
alter table sched_employees add constraint sched_employees_role_chk check (role in ('employee','superior','admin','locum'));
-- 2) admin may delete approved/rejected history records (pending ones cannot be deleted)
create policy cr_del on sched_change_requests for delete to authenticated using (sched_is_admin() and status <> 'pending');
