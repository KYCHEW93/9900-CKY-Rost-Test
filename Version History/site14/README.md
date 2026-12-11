# Update to v14
1. Supabase > SQL Editor: run `supabase/migration_v14.sql` ONCE (after v13). If it shows an error, do not run it again - send me the message.
2. Open index.html, paste your SUPABASE_URL and SUPABASE_ANON_KEY at the top, save, replace the old file on your host (keep ScheduleTemplate.xlsx beside it).

New
- A superior now sees their own row (blue) on the Employees tab and can change ONLY: In schedule?, Always off on, Outlets allowed. All other fields on that row stay admin-only (enforced in the database).
- Employees and locums get a "My work hours" card on My schedule (week by week Mon-Sun + month total, own hours only, shown once the month is confirmed).
- Duplicate employee code / email now shows a clear message.
