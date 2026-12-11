-- OPTIONAL: emails the superior/admin when a change request arrives (via a free Google Apps Script, see apps_script_email.gs).
-- 1) Deploy the Apps Script first and copy its Web app URL. 2) Replace the URL and the secret below (same secret as in the script). 3) Run.
create extension if not exists pg_net with schema extensions;
create or replace function sched_notify() returns trigger language plpgsql security definer set search_path=public, extensions as $$
declare emp text; byn text;
begin
  select name into emp from sched_employees where id=new.employee_id;
  select name into byn from sched_employees where id=new.requested_by;
  begin
    perform net.http_post(url := 'PASTE-YOUR-APPS-SCRIPT-WEB-APP-URL', headers := '{"Content-Type":"application/json"}'::jsonb,
      body := jsonb_build_object('secret','CHANGE-THIS-SECRET','employee',emp,'requested_by',byn,
        'on_behalf', (new.requested_by is not null and new.requested_by <> new.employee_id),'month',new.month,'day',new.day,'reason',new.reason));
  exception when others then null;  -- an email problem must never block the request itself
  end;
  return new;
end $$;
create trigger sched_notify_trg after insert on sched_change_requests for each row execute function sched_notify();
