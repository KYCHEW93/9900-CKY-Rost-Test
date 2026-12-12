-- Run ONCE after migration_v14.sql.  Lets a superior re-order rows including their OWN row (fixes the "jumps back" bug).
create or replace function sched_guard_self_edit() returns trigger language plpgsql security definer set search_path=public as $$
begin
  if sched_is_admin() then return new; end if;
  if old.id = sched_my_id() then   -- someone editing their own row: only these columns may differ
    if (to_jsonb(new) - 'outlet_ids' - 'in_schedule' - 'off_days' - 'sort_order') is distinct from (to_jsonb(old) - 'outlet_ids' - 'in_schedule' - 'off_days' - 'sort_order') then
      raise exception 'You can only change In schedule, Always off on and Outlets allowed on your own row';
    end if;
  end if;
  return new;
end $$;
