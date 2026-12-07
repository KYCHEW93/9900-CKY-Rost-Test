-- Run AFTER schema.sql + seed.sql (safe to run once on your existing database). Adds outlets, requests, month confirmation.
create table sched_outlets(id uuid primary key default gen_random_uuid(), name text not null, site_id text,
  in_time text, out_time text, active boolean not null default true);
alter table sched_employees add column outlet_ids uuid[] not null default '{}';   -- outlets this person may work; empty = any
alter table sched_employees add column in_schedule boolean not null default true; -- false = not rostered (e.g. the admin)
update sched_employees set in_schedule=false where emp_no='ADMIN';
alter table sched_shifts add column outlet_id uuid references sched_outlets on delete set null;
create table sched_months(month text primary key, status text not null default 'collecting' check (status in ('collecting','confirmed')));
create table sched_requests(month text, employee_id uuid references sched_employees on delete cascade,
  day int check (day between 1 and 31), kind text not null check (kind in ('H','o','w','L')), primary key(month,employee_id,day));
-- H = hard off, o = prefer off, w = prefer work, L = locked shift (superior/admin only)

create function sched_month_confirmed(p_month text) returns boolean language sql stable security definer set search_path=public as
$$ select coalesce((select status='confirmed' from sched_months where month=p_month),false) $$;

alter table sched_outlets enable row level security; alter table sched_months enable row level security; alter table sched_requests enable row level security;
create policy out_read  on sched_outlets for select to authenticated using (sched_my_id() is not null);
create policy out_admin on sched_outlets for all to authenticated using (sched_is_admin()) with check (sched_is_admin());
create policy mon_read  on sched_months for select to authenticated using (sched_my_id() is not null);
create policy rq_read   on sched_requests for select to authenticated using (sched_is_staff() or employee_id=sched_my_id());
create policy rq_staff  on sched_requests for all to authenticated using (sched_is_staff()) with check (sched_is_staff());
create policy rq_own    on sched_requests for all to authenticated
  using (employee_id=sched_my_id() and not sched_month_confirmed(month))
  with check (employee_id=sched_my_id() and kind in ('H','o','w') and not sched_month_confirmed(month));
-- employees now only SEE shifts once the month is confirmed, and no longer edit shifts directly
drop policy sh_read on sched_shifts; drop policy sh_own on sched_shifts;
create policy sh_read on sched_shifts for select to authenticated
  using (sched_is_staff() or (employee_id=sched_my_id() and sched_month_confirmed(month)));

create function sched_set_month(p_month text, p_status text) returns void language plpgsql security definer set search_path=public as $$
begin
  if not sched_is_staff() then raise exception 'Not allowed'; end if;
  insert into sched_months(month,status) values(p_month,p_status) on conflict(month) do update set status=excluded.status;
end $$;

create or replace function sched_request_change(p_month text, p_day int, p_new jsonb, p_reason text) returns void language plpgsql security definer set search_path=public as $$
declare d date := to_date(p_month||'-'||lpad(p_day::text,2,'0'),'YYYY-MM-DD'); eid uuid := sched_my_id(); old jsonb;
        month_end date := (to_date(p_month||'-01','YYYY-MM-DD') + interval '1 month - 1 day')::date;
begin
  if eid is null then raise exception 'No active employee record for this login'; end if;
  if coalesce(trim(p_reason),'')='' then raise exception 'A reason is required'; end if;
  if not sched_month_confirmed(p_month) then raise exception 'This month is not confirmed yet'; end if;
  if d < current_date - 3 then raise exception 'More than 3 days back-dated: please ask your superior to edit it directly'; end if;
  if current_date > month_end - 2 then raise exception 'Change requests for this month are closed: please ask your superior'; end if;
  select jsonb_build_object('outlet_id',outlet_id,'in_time',in_time,'out_time',out_time,'code',code,'site_id',site_id) into old
    from sched_shifts where month=p_month and employee_id=eid and day=p_day;
  insert into sched_change_requests(month,employee_id,day,old_value,new_value,reason,backdated)
  values(p_month,eid,p_day,old,p_new,p_reason,d < current_date);
end $$;

create or replace function sched_decide_change(p_id bigint, p_approve boolean, p_note text) returns void language plpgsql security definer set search_path=public as $$
declare r sched_change_requests;
begin
  if not sched_is_staff() then raise exception 'Not allowed'; end if;
  select * into r from sched_change_requests where id=p_id and status='pending' for update;
  if not found then raise exception 'Request already decided'; end if;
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

-- permissions for the app (same pattern as before)
grant select, insert, update, delete on sched_outlets, sched_months, sched_requests to authenticated;
grant execute on function sched_month_confirmed(text), sched_set_month(text,text) to authenticated;
