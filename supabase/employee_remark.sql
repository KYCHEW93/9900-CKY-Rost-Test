-- Run ONCE (Supabase > SQL Editor) BEFORE uploading the new index.html: adds the Remark column on employees.
alter table sched_employees add column if not exists remark text;
notify pgrst, 'reload schema';
