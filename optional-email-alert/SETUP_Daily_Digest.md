# Daily digest setup (about 10 minutes, one time)

What it does: every day at 9:00 AM Malaysia time, each **superior** gets one email listing the **pending change requests of their own team**. If their team has nothing pending, no email is sent. Admins and locums do not receive it.

Who receives it is taken from the Employees tab: an active person with role **superior**, a **team** assigned, and a **login email** filled in.

## Step 1 – Google Apps Script (sends the email)
1. Go to https://script.google.com and click **New project**.
2. Delete the sample code and paste in everything from `apps_script_digest.gs`.
3. Change `SECRET` to a password of your own (any long random text) and `APP_URL` to your site address.
4. Click **Run > testEmail**. Google asks you to authorise: allow it. A sample digest arrives in your own inbox.
5. Click **Deploy > New deployment > Web app**. Execute as: **Me**. Who has access: **Anyone**. Click **Deploy** and copy the **Web app URL**.

## Step 2 – Supabase (finds the requests and schedules it)
1. Open `daily_digest.sql` in a text editor.
2. Replace `PASTE-YOUR-APPS-SCRIPT-WEB-APP-URL` with the URL from Step 1, and `CHANGE-THIS-SECRET` with the **same secret** you put in the script.
3. In Supabase go to **SQL Editor**, paste the whole file and click **Run**. (If it complains about extensions, go to Database > Extensions, switch on `pg_cron` and `pg_net`, then run again.)

## Step 3 – Test
1. Make sure a superior with a team and email exists, and that their team has at least one pending change request.
2. In the SQL Editor run: `select sched_send_digest();`
3. It returns the number of emails sent, and the superior receives one within a minute.

## Good to know
- If a superior's email does not arrive, check spam, then check Apps Script > Executions.
- To see past runs: `select status, return_message, start_time from cron.job_run_details order by start_time desc limit 10;`
- To stop the digest: `select cron.unschedule('sched_daily_digest');`
- Free Supabase projects pause after about a week of no use, and the digest pauses with them. Opening the project wakes it up.
- Changing the send time: edit `0 1 * * *` in the SQL (minute, hour in UTC) and run the last two lines again. Malaysia time is UTC+8, so 9 AM = 01:00 UTC.
