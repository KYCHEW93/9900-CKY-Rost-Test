-- Run ONCE after migration_v3.sql.
alter table sched_employees add column sort_order int not null default 0;
alter table sched_outlets   add column sort_order int not null default 0;
update sched_employees e set sort_order=s.rn from (select id, row_number() over (order by emp_no) rn from sched_employees) s where s.id=e.id;
update sched_outlets   o set sort_order=s.rn from (select id, row_number() over (order by name)   rn from sched_outlets)   s where s.id=o.id;
alter table sched_change_requests add column requested_by uuid references sched_employees on delete set null; -- who sent it (differs from employee_id = on behalf)

-- colleagues' names only (no emails/roles) so employees can see the team
create view sched_team as
  select id, name, dept, position, sort_order from sched_employees where active and in_schedule and sched_my_id() is not null;
revoke all on sched_team from anon; grant select on sched_team to authenticated;

-- every registered employee can now see everyone's marks, and everyone's shifts once the month is confirmed
create policy rq_team on sched_requests for select to authenticated using (sched_my_id() is not null);
drop policy sh_read on sched_shifts;
create policy sh_read on sched_shifts for select to authenticated
  using (sched_is_staff() or (sched_my_id() is not null and sched_month_confirmed(month)));
drop policy cr_read on sched_change_requests;
create policy cr_read on sched_change_requests for select to authenticated
  using (sched_is_staff() or employee_id=sched_my_id() or requested_by=sched_my_id());

-- change requests can now be sent on behalf of a colleague (always needs superior approval)
drop function sched_request_change(text, int, jsonb, text);
create function sched_request_change(p_month text, p_day int, p_new jsonb, p_reason text, p_employee uuid default null) returns void
language plpgsql security definer set search_path=public as $$
declare d date := to_date(p_month||'-'||lpad(p_day::text,2,'0'),'YYYY-MM-DD'); v_me uuid := sched_my_id(); eid uuid; old jsonb;
        month_end date := (to_date(p_month||'-01','YYYY-MM-DD') + interval '1 month - 1 day')::date;
begin
  if v_me is null then raise exception 'No active employee record for this login'; end if;
  eid := coalesce(p_employee, v_me);
  if eid <> v_me and not exists(select 1 from sched_employees where id=eid and active and in_schedule) then raise exception 'Unknown employee'; end if;
  if coalesce(trim(p_reason),'')='' then raise exception 'A reason is required'; end if;
  if not sched_month_confirmed(p_month) then raise exception 'This month is not confirmed yet'; end if;
  if d < current_date - 3 then raise exception 'More than 3 days back-dated: please ask your superior to edit it directly'; end if;
  if current_date > month_end - 2 then raise exception 'Change requests for this month are closed: please ask your superior'; end if;
  select jsonb_build_object('outlet_id',outlet_id,'in_time',in_time,'out_time',out_time,'code',code,'site_id',site_id) into old
    from sched_shifts where month=p_month and employee_id=eid and day=p_day;
  insert into sched_change_requests(month,employee_id,day,old_value,new_value,reason,backdated,requested_by)
  values(p_month,eid,p_day,old,p_new,p_reason,d < current_date,v_me);
end $$;
grant execute on function sched_request_change(text,int,jsonb,text,uuid) to authenticated;
