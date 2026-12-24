-- Daily email digest of PENDING change requests, one email per superior, covering ONLY that superior's own team.
-- Sent at 9:00 AM Malaysia time every day, and only if that team has something pending.
-- Run ONCE in Supabase > SQL Editor, AFTER deploying apps_script_digest.gs.
-- Before running: replace PASTE-YOUR-APPS-SCRIPT-WEB-APP-URL and CHANGE-THIS-SECRET below (the secret must match apps_script_digest.gs).

create extension if not exists pg_net with schema extensions;
create extension if not exists pg_cron;

-- shows a shift value the same way the app does (leave code / outlet name / times)
create or replace function sched_val_text(v jsonb) returns text language sql stable as $$
  select case when v is null then '—' else
    coalesce(nullif(v->>'code',''),
             (select o.name from sched_outlets o where o.id::text = v->>'outlet_id'),
             case when v->>'in_time' is not null then (v->>'in_time') || '-' || coalesce(v->>'out_time','') end,
             'cleared') end $$;

create or replace function sched_send_digest() returns int language plpgsql security definer set search_path = public, extensions as $$
declare s record; items jsonb; n int := 0;
begin
  for s in
    select e.email, e.name, e.team_id, t.name as team_name
    from sched_employees e join sched_teams t on t.id = e.team_id
    where e.role = 'superior' and e.active and coalesce(t.active, true) and coalesce(e.email, '') <> ''
  loop
    select jsonb_agg(jsonb_build_object(
             'employee', emp.name,
             'on_behalf_by', case when r.requested_by is not null and r.requested_by <> r.employee_id then rb.name end,
             'month', r.month, 'day', r.day,
             'from', sched_val_text(r.old_value), 'to', sched_val_text(r.new_value),
             'reason', r.reason,
             'days_waiting', floor(extract(epoch from now() - r.requested_at) / 86400)::int) order by r.requested_at)
      into items
      from sched_change_requests r
      join sched_employees emp on emp.id = r.employee_id
      left join sched_employees rb on rb.id = r.requested_by
     where r.status = 'pending' and emp.team_id = s.team_id;

    if items is null then continue; end if;          -- nothing pending for this team: no email

    begin
      perform net.http_post(
        url := 'https://script.google.com/macros/s/AKfycbyUpLZxT-3C2gne7ZrP4SxMvtqk6tw5sNqJgyfske3kK42Wc4sbzZLHQLYDU0nRLUDmKg/exec',
        headers := '{"Content-Type":"application/json"}'::jsonb,
        body := jsonb_build_object('secret', 'abcd1234abcd', 'to', s.email, 'name', s.name, 'team', s.team_name, 'items', items));
      n := n + 1;
    exception when others then null;                 -- one failed email must not stop the others
    end;
  end loop;
  return n;                                          -- number of emails sent
end $$;

-- only the scheduler / SQL Editor may run it, not people using the app
revoke execute on function sched_send_digest() from public, anon, authenticated;

-- 9:00 AM Malaysia time (UTC+8) = 01:00 UTC, every day
select cron.unschedule(jobid) from cron.job where jobname = 'sched_daily_digest';
select cron.schedule('sched_daily_digest', '0 1 * * *', 'select sched_send_digest()');

-- TEST (send right now, only to superiors whose team has pending requests; shows how many emails were sent):
--   select sched_send_digest();
-- CHECK the schedule:   select jobname, schedule, active from cron.job;
-- CHECK past runs:      select status, return_message, start_time from cron.job_run_details order by start_time desc limit 10;
-- TURN OFF the digest:  select cron.unschedule('sched_daily_digest');
