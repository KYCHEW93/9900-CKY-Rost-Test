-- Run ONCE (Supabase > SQL Editor).
-- New rule for change requests: any date in the CURRENT month (also days already past) and any later month.
-- Earlier months are closed. Malaysia time. The old "3 days back" and "closes 2 days before month end" limits are removed.
-- Only those two lines of the live function are edited; everything else in it stays as it is. If they cannot be found, nothing changes.
do $patch$
declare f record; src text; new text; done int := 0;
  back  constant text := 'if\s+d\s*<\s*current_date\s*-\s*3\s+then\s+raise\s+exception\s+''[^'']*''\s*;\s*end\s+if\s*;';
  close constant text := 'if\s+current_date\s*>\s*month_end\s*-\s*2\s+then\s+raise\s+exception\s+''[^'']*''\s*;\s*end\s+if\s*;';
begin
  for f in select p.oid from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'sched_request_change' loop
    src := pg_get_functiondef(f.oid);
    if position('Past months are closed' in src) > 0 then raise notice 'Already updated'; done := done + 1; continue; end if;
    if src !~* back or src !~* close then raise exception 'The date rules were not found in the live function. Nothing was changed.'; end if;
    new := regexp_replace(src, back, 'if d < date_trunc(''month'', now() at time zone ''Asia/Kuala_Lumpur'')::date then raise exception ''Past months are closed for change requests: please ask your superior''; end if;', 'i');
    new := regexp_replace(new, close, '', 'i');
    execute new; done := done + 1;
  end loop;
  if done = 0 then raise exception 'Function sched_request_change was not found'; end if;
end $patch$;
