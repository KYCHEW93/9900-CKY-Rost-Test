# v15 - your Supabase details now live in config.js (no database change)
ONE-TIME SETUP
1. Copy config-example.js, rename the copy to config.js, fill in SUPABASE_URL and SUPABASE_ANON_KEY (same values you used before).
2. Upload config.js and the new index.html to your site (same folder as ScheduleTemplate.xlsx).

FUTURE UPDATES
Just replace index.html. config.js is never part of an update, so your details (and your idle-time / 44h settings) stay put.
If you ever see "config.js is missing", the file is not next to index.html or still has the placeholder text.
