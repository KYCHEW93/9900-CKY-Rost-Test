-- Run ONCE after migration_v13.sql.
-- A superior may change only 3 settings on THEIR OWN row: In schedule?, Always off on, Outlets allowed. Everything else stays admin-only.
create function sched_my_role() returns text language sql stable security definer set search_path=public as
$$ select role from sched_employees where email=lower(auth.jwt()->>'email') and active $$;
create policy emp_self on sched_employees for update to authenticated
  using (id=sched_my_id() and sched_my_role()='superior') with check (id=sched_my_id() and sched_my_role()='superior');
create function sched_guard_self_edit() returns trigger language plpgsql security definer set search_path=public as $$
begin
  if sched_is_admin() then return new; end if;
  if old.id = sched_my_id() then   -- someone editing their own row: only the 3 allowed columns may differ
    if (to_jsonb(new) - 'outlet_ids' - 'in_schedule' - 'off_days') is distinct from (to_jsonb(old) - 'outlet_ids' - 'in_schedule' - 'off_days') then
      raise exception 'You can only change In schedule, Always off on and Outlets allowed on your own row';
    end if;
  end if;
  return new;
end $$;
create trigger sched_guard_self_edit_trg before update on sched_employees for each row execute function sched_guard_self_edit();
grant execute on function sched_my_role() to authenticated;
