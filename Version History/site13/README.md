# Update to v13 – MULTIPLE TEAMS
1. Supabase > SQL Editor: run `supabase/migration_v13.sql` ONCE (after v10). If it shows an error, do NOT run it again - send me the message.
2. Open index.html, paste your SUPABASE_URL and SUPABASE_ANON_KEY at the top, save, replace the old file on your host (keep ScheduleTemplate.xlsx beside it).

## What changes
- Everything you have now moves into "Team 1" (admin: Teams tab > rename it, set its Location text for the Excel export).
- Admin: new "Teams" tab, and a team selector at the top. Everything (schedule, outlets, employees, history, hours, export) shows the selected team.
- Superior: sees and manages ONLY their own team (schedule, requests, hours, export, plus adding/editing the employees/locums and outlets of that team). A superior cannot see or change other superiors/admins.
- Employee / locum: see only their own team. Each team confirms its own month.

## Setting up a second team
1. Teams tab > add "Team 2" with its Location.
2. Choose Team 2 in the header selector > Outlets tab > add (or batch-upload) its outlets.
3. Employees tab > add or batch-upload its people; to move an existing person, change their "Team" column (admin only). Give the team's superior the role "superior" (create their login in Supabase Authentication as before).
