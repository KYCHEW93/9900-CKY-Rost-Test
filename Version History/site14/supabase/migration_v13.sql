-- Run ONCE after migration_v10.sql.  MULTI-TEAM: adds teams, scopes every screen/permission to a team.
-- Your existing people, outlets and schedules are moved into a first team called "Team 1" (rename it in the Teams tab).
create table sched_teams(id uuid primary key default gen_random_uuid(), name text not null, location text,
  active boolean not null default true, sort_order int not null default 0);
insert into sched_teams(name, location, sort_order) values('Team 1', 'Rymnet HQ', 1);   -- location is printed on that team's Excel export
alter table sched_employees add column team_id uuid references sched_teams;   -- the admin may stay without a team
alter table sched_outlets   add column team_id uuid references sched_teams;
update sched_employees set team_id=(select id from sched_teams order by sort_order limit 1);
update sched_outlets   set team_id=(select id from sched_teams order by sort_order limit 1);
alter table sched_outlets alter column team_id set not null;
-- each team confirms its own month
alter table sched_months add column team_id uuid references sched_teams;
update sched_months set team_id=(select id from sched_teams order by sort_order limit 1);
alter table sched_months alter column team_id set not null;
alter table sched_months drop constraint sched_months_pkey;
alter table sched_months add primary key (month, team_id);

-- helpers
create function sched_my_team() returns uuid language sql stable security definer set search_path=public as
$$ select team_id from sched_employees where email=lower(auth.jwt()->>'email') and active $$;
create function sched_emp_team(p_emp uuid) returns uuid language sql stable security definer set search_path=public as
$$ select team_id from sched_employees where id=p_emp $$;
-- admin can manage every team; a superior only their own
create function sched_can_manage(p_team uuid) returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from sched_employees where email=lower(auth.jwt()->>'email') and active
     and (role='admin' or (role='superior' and team_id is not null and team_id=p_team))) $$;
create function sched_month_confirmed(p_month text, p_team uuid) returns boolean language sql stable security definer set search_path=public as
$$ select coalesce((select status='confirmed' from sched_months where month=p_month and team_id=p_team),false) $$;

-- replace the old "see everything" rules with team-scoped ones
drop policy emp_read on sched_employees;  drop policy emp_admin on sched_employees;
drop policy out_read on sched_outlets;    drop policy out_admin on sched_outlets;
drop policy mon_read on sched_months;
drop policy rq_read on sched_requests;    drop policy rq_staff on sched_requests; drop policy rq_own on sched_requests; drop policy rq_team on sched_requests;
drop policy sh_read on sched_shifts;      drop policy sh_staff on sched_shifts;
drop policy cr_read on sched_change_requests; drop policy cr_del on sched_change_requests;
drop function sched_month_confirmed(text);
drop function sched_set_month(text, text);

alter table sched_teams enable row level security;
create policy team_read  on sched_teams for select to authenticated using (sched_is_admin() or id=sched_my_team());
create policy team_admin on sched_teams for all to authenticated using (sched_is_admin()) with check (sched_is_admin());
create policy emp_read   on sched_employees for select to authenticated using (id=sched_my_id() or sched_can_manage(team_id));
create policy emp_admin  on sched_employees for all to authenticated using (sched_is_admin()) with check (sched_is_admin());
create policy emp_sup    on sched_employees for all to authenticated   -- a superior manages employees/locums of their own team only
  using (sched_can_manage(team_id) and role in ('employee','locum')) with check (sched_can_manage(team_id) and role in ('employee','locum'));
create policy out_read   on sched_outlets for select to authenticated using (sched_is_admin() or team_id=sched_my_team());
create policy out_write  on sched_outlets for all to authenticated using (sched_can_manage(team_id)) with check (sched_can_manage(team_id));
create policy mon_read   on sched_months for select to authenticated using (sched_is_admin() or team_id=sched_my_team());
create policy sh_read    on sched_shifts for select to authenticated
  using (sched_can_manage(sched_emp_team(employee_id)) or (sched_emp_team(employee_id)=sched_my_team() and sched_month_confirmed(month, sched_emp_team(employee_id))));
create policy sh_manage  on sched_shifts for all to authenticated
  using (sched_can_manage(sched_emp_team(employee_id))) with check (sched_can_manage(sched_emp_team(employee_id)));
create policy rq_read    on sched_requests for select to authenticated using (sched_can_manage(sched_emp_team(employee_id)) or sched_emp_team(employee_id)=sched_my_team());
create policy rq_manage  on sched_requests for all to authenticated
  using (sched_can_manage(sched_emp_team(employee_id))) with check (sched_can_manage(sched_emp_team(employee_id)));
create policy rq_own     on sched_requests for all to authenticated
  using (employee_id=sched_my_id() and not sched_month_confirmed(month, sched_my_team()))
  with check (employee_id=sched_my_id() and kind in ('H','o','w') and not sched_month_confirmed(month, sched_my_team()));
create policy cr_read    on sched_change_requests for select to authenticated
  using (sched_can_manage(sched_emp_team(employee_id)) or employee_id=sched_my_id() or requested_by=sched_my_id());
create policy cr_del     on sched_change_requests for delete to authenticated using (sched_is_admin() and status <> 'pending');

-- colleagues' names: own team only
create or replace view sched_team as
  select id, name, dept, position, sort_order from sched_employees
  where active and in_schedule and team_id = sched_my_team() and sched_my_id() is not null;

create function sched_set_month(p_month text, p_team uuid, p_status text) returns void language plpgsql security definer set search_path=public as $$
begin
  if not sched_can_manage(p_team) then raise exception 'Not allowed'; end if;
  insert into sched_months(month, team_id, status) values(p_month, p_team, p_status)
  on conflict(month, team_id) do update set status=excluded.status;
end $$;

create or replace function sched_request_change(p_month text, p_day int, p_new jsonb, p_reason text, p_employee uuid default null) returns void
language plpgsql security definer set search_path=public as $$
declare d date := to_date(p_month||'-'||lpad(p_day::text,2,'0'),'YYYY-MM-DD'); v_me uuid := sched_my_id(); eid uuid; v_team uuid; old jsonb;
        month_end date := (to_date(p_month||'-01','YYYY-MM-DD') + interval '1 month - 1 day')::date;
begin
  if v_me is null then raise exception 'No active employee record for this login'; end if;
  eid := coalesce(p_employee, v_me); v_team := sched_emp_team(eid);
  if eid <> v_me and not exists(select 1 from sched_employees where id=eid and active and in_schedule and team_id=sched_my_team()) then raise exception 'Unknown employee'; end if;
  if coalesce(trim(p_reason),'')='' then raise exception 'A reason is required'; end if;
  if not sched_month_confirmed(p_month, v_team) then raise exception 'This month is not confirmed yet'; end if;
  if d < current_date - 3 then raise exception 'More than 3 days back-dated: please ask your superior to edit it directly'; end if;
  if current_date > month_end - 2 then raise exception 'Change requests for this month are closed: please ask your superior'; end if;
  select jsonb_build_object('outlet_id',outlet_id,'in_time',in_time,'out_time',out_time,'code',code,'site_id',site_id) into old
    from sched_shifts where month=p_month and employee_id=eid and day=p_day;
  insert into sched_change_requests(month,employee_id,day,old_value,new_value,reason,backdated,requested_by)
  values(p_month,eid,p_day,old,p_new,p_reason,d < current_date,v_me);
end $$;

create or replace function sched_decide_change(p_id bigint, p_approve boolean, p_note text) returns void language plpgsql security definer set search_path=public as $$
declare r sched_change_requests;
begin
  select * into r from sched_change_requests where id=p_id and status='pending' for update;
  if not found then raise exception 'Request already decided'; end if;
  if not sched_can_manage(sched_emp_team(r.employee_id)) then raise exception 'Not allowed'; end if;
  update sched_change_requests set status=case when p_approve then 'approved' else 'rejected' end,
    decided_by=auth.jwt()->>'email', decided_at=now(), decision_note=p_note where id=p_id;
  if p_approve then
    if r.new_value->>'outlet_id' is null and r.new_value->>'code' is null and r.new_value->>'in_time' is null then
      delete from sched_shifts where month=r.month and employee_id=r.employee_id and day=r.day;
    else
      insert into sched_shifts(month,employee_id,day,outlet_id,in_time,out_time,code,site_id)
      values(r.month,r.employee_id,r.day,nullif(r.new_value->>'outlet_id','')::uuid,r.new_value->>'in_time',r.new_value->>'out_time',r.new_value->>'code',r.new_value->>'site_id')
      on conflict(month,employee_id,day) do update set outlet_id=excluded.outlet_id,in_time=excluded.in_time,out_time=excluded.out_time,code=excluded.code,site_id=excluded.site_id;
    end if;
  end if;
end $$;

grant select, insert, update, delete on sched_teams to authenticated;
grant execute on function sched_my_team(), sched_emp_team(uuid), sched_can_manage(uuid), sched_month_confirmed(text,uuid), sched_set_month(text,uuid,text) to authenticated;
