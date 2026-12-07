-- Run ONCE after migration_v7.sql.
-- Records WHEN each date request (hard off / prefer off / prefer work) was made. Set by the server, so it cannot be faked.
alter table sched_requests add column marked_at timestamptz not null default now();  -- existing marks get today's time (the real time is unknown)
create function sched_touch_mark() returns trigger language plpgsql as $$
begin
  if tg_op = 'INSERT' or new.kind <> old.kind then new.marked_at := now();   -- new mark, or the request type was changed
  else new.marked_at := old.marked_at; end if;
  return new;
end $$;
create trigger sched_touch_mark_trg before insert or update on sched_requests for each row execute function sched_touch_mark();
