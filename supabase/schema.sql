-- Run this whole file once in Supabase > SQL Editor.
create table sched_employees(
  id uuid primary key default gen_random_uuid(),
  emp_no text unique not null, name text not null, dept text, position text,
  email text unique,  -- work Google email; stored lowercase. Needed for login.
  role text not null default 'employee' check (role in ('employee','superior','admin')),
  active boolean not null default true);
create table sched_leave_codes(code text primary key, description text not null, remark text);
create table sched_plans(month text, employee_id uuid references sched_employees on delete cascade,
  status text not null default 'draft' check (status in ('draft','submitted','approved')),
  primary key(month, employee_id));
create table sched_shifts(month text, employee_id uuid references sched_employees on delete cascade, day int check (day between 1 and 31),
  in_time text, out_time text, code text, site_id text, primary key(month, employee_id, day));
create table sched_change_requests(id bigserial primary key, month text not null,
  employee_id uuid not null references sched_employees on delete cascade, day int not null,
  old_value jsonb, new_value jsonb not null, reason text not null, backdated boolean not null default false,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  requested_at timestamptz not null default now(), decided_by text, decided_at timestamptz, decision_note text);

-- who is logged in?
create function sched_my_id() returns uuid language sql stable security definer set search_path=public as
$$ select id from sched_employees where email=lower(auth.jwt()->>'email') and active $$;
create function sched_is_staff() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from sched_employees where email=lower(auth.jwt()->>'email') and active and role in('superior','admin')) $$;
create function sched_is_admin() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from sched_employees where email=lower(auth.jwt()->>'email') and active and role='admin') $$;

-- row level security
alter table sched_employees enable row level security; alter table sched_leave_codes enable row level security;
alter table sched_plans enable row level security; alter table sched_shifts enable row level security;
alter table sched_change_requests enable row level security;
create policy emp_read  on sched_employees for select to authenticated using (sched_is_staff() or id=sched_my_id());
create policy emp_admin on sched_employees for all to authenticated using (sched_is_admin()) with check (sched_is_admin());
create policy lc_read   on sched_leave_codes for select to authenticated using (sched_my_id() is not null);
create policy lc_admin  on sched_leave_codes for all to authenticated using (sched_is_admin()) with check (sched_is_admin());
create policy plan_read on sched_plans for select to authenticated using (sched_is_staff() or employee_id=sched_my_id());
create policy cr_read   on sched_change_requests for select to authenticated using (sched_is_staff() or employee_id=sched_my_id());
create policy sh_read   on sched_shifts for select to authenticated using (sched_is_staff() or employee_id=sched_my_id());
create policy sh_staff  on sched_shifts for all to authenticated using (sched_is_staff()) with check (sched_is_staff());
create policy sh_own    on sched_shifts for all to authenticated
  using (employee_id=sched_my_id() and coalesce((select status from sched_plans p where p.month=sched_shifts.month and p.employee_id=sched_shifts.employee_id),'draft')='draft')
  with check (employee_id=sched_my_id() and coalesce((select status from sched_plans p where p.month=sched_shifts.month and p.employee_id=sched_shifts.employee_id),'draft')='draft');
-- sched_plans and sched_change_requests are written ONLY through the functions below.

create function sched_submit_plan(p_month text) returns void language plpgsql security definer set search_path=public as $$
begin
  if sched_my_id() is null then raise exception 'No active employee record for this login'; end if;
  insert into sched_plans(month,employee_id,status) values(p_month,sched_my_id(),'submitted')
  on conflict(month,employee_id) do update set status='submitted' where sched_plans.status='draft';
end $$;

create function sched_decide_plan(p_month text, p_emp uuid, p_approve boolean) returns void language plpgsql security definer set search_path=public as $$
begin
  if not sched_is_staff() then raise exception 'Not allowed'; end if;
  insert into sched_plans(month,employee_id,status) values(p_month,p_emp,case when p_approve then 'approved' else 'draft' end)
  on conflict(month,employee_id) do update set status=excluded.status;
end $$;

-- RULES: back-dated up to 3 days; request window closes 2 days before month end. Change the numbers here to adjust.
create function sched_request_change(p_month text, p_day int, p_new jsonb, p_reason text) returns void language plpgsql security definer set search_path=public as $$
declare d date := to_date(p_month||'-'||lpad(p_day::text,2,'0'),'YYYY-MM-DD'); eid uuid := sched_my_id(); old jsonb;
        month_end date := (to_date(p_month||'-01','YYYY-MM-DD') + interval '1 month - 1 day')::date;
begin
  if eid is null then raise exception 'No active employee record for this login'; end if;
  if coalesce(trim(p_reason),'')='' then raise exception 'A reason is required'; end if;
  if not exists(select 1 from sched_plans where month=p_month and employee_id=eid and status='approved') then raise exception 'Your baseline schedule is not approved yet'; end if;
  if d < current_date - 3 then raise exception 'More than 3 days back-dated: please ask your superior to edit it directly'; end if;
  if current_date > month_end - 2 then raise exception 'Change requests for this month are closed: please ask your superior'; end if;
  select jsonb_build_object('in_time',in_time,'out_time',out_time,'code',code,'site_id',site_id) into old
    from sched_shifts where month=p_month and employee_id=eid and day=p_day;
  insert into sched_change_requests(month,employee_id,day,old_value,new_value,reason,backdated)
  values(p_month,eid,p_day,old,p_new,p_reason,d < current_date);
end $$;

create function sched_decide_change(p_id bigint, p_approve boolean, p_note text) returns void language plpgsql security definer set search_path=public as $$
declare r sched_change_requests;
begin
  if not sched_is_staff() then raise exception 'Not allowed'; end if;
  select * into r from sched_change_requests where id=p_id and status='pending' for update;
  if not found then raise exception 'Request already decided'; end if;
  update sched_change_requests set status=case when p_approve then 'approved' else 'rejected' end,
    decided_by=auth.jwt()->>'email', decided_at=now(), decision_note=p_note where id=p_id;
  if p_approve then
    insert into sched_shifts(month,employee_id,day,in_time,out_time,code,site_id)
    values(r.month,r.employee_id,r.day,r.new_value->>'in_time',r.new_value->>'out_time',r.new_value->>'code',r.new_value->>'site_id')
    on conflict(month,employee_id,day) do update set in_time=excluded.in_time,out_time=excluded.out_time,code=excluded.code,site_id=excluded.site_id;
  end if;
end $$;
