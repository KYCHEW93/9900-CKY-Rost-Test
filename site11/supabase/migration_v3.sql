-- Run ONCE after migration_v2.sql.
alter table sched_outlets   add column optional_days int[] not null default '{}'; -- weekdays (0=Mon..6=Sun) this outlet may be left empty
alter table sched_employees add column off_days      int[] not null default '{}'; -- weekdays (0=Mon..6=Sun) this person never works
