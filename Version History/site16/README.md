# v16
1. Supabase > SQL Editor: run migration_v16.sql ONCE (fixes the re-ordering bug for superiors).
2. Replace index.html on your site. Also upload CPRMS_Template.xlsx NEXT TO index.html (same place as ScheduleTemplate.xlsx). Keep your existing config.js.

Fixed: idle auto sign-out works again (it had been lost in an earlier update); a superior's own row now keeps its position when re-ordering.
New: "Download for Rymnet" (the old template) and "Download for CPRMS" (week blocks: OUTLET@hours H, leave code, blank for off days; OD/RD omitted).
