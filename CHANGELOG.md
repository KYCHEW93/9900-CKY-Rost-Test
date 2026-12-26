# RX Schedule – Changelog

Newest version first. To release a new version: (1) change `APP_VERSION` near the top of the script in `index.html`
(search for `APP_VERSION`), (2) add an entry here. `config.js` does not need to be touched or re-uploaded.
Version numbering: MAJOR.MINOR.PATCH – e.g. v2.2.0 for a new feature, v2.1.4 for a small fix or wording change.

Legend: **Added** new things · **Changed** existing behaviour · **Fixed** bugs · **Database** SQL to run in Supabase

---

## v2.7.0 – 2026-12-25

### Added
- **Remark column** on the Employees tab, for noting each person's preferences. By default it sits after "Outlets allowed" (admins also see "Team" after it).
- **Re-arrange columns** on the Employees tab: drag a column heading, or click "Arrange columns" and use ◀ ▶ (for phones). "Reset order" restores the default. The order is remembered in that browser only.

### Database
- Run `supabase/employee_remark.sql` once, **before** uploading the new `index.html`.

### Files to re-upload
- `index.html`

---

## v2.6.0 – 2026-12-25

### Changed
- **Change requests are allowed for any date in the current month (including days already past) and any later month.** The "not more than 3 days back-dated" limit and the "closes 2 days before month end" limit are removed. Earlier months are closed. Dates follow Malaysia time.
  - The month must still be confirmed, and every request still needs approval. Past dates are still tagged "back-dated".

### Database
- Run `supabase/change_request_dates.sql` once in the Supabase SQL Editor.

### Files to re-upload
- `index.html`

---

## v2.5.1 – 2026-12-25

### Changed
- **Swapping on phones is now press and hold.** Hold a shift for about half a second until it is outlined, then tap the other cell (you can scroll first). Tap the same cell or "Cancel" to stop. The "Swap mode" button was removed. Dragging with a mouse is unchanged.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.5.0 – 2026-12-15

### Added
- **Drag to swap shifts.** Drag a shift onto another date or another person's cell to swap the two (dropping on a blank cell moves it). On phones, turn on **⇄ Swap mode** and tap the two cells.
  - **Team schedule (superiors):** applies directly. A confirmed month asks for confirmation first. Can be undone with Ctrl+Z / Undo as one step.
  - **Team view (confirmed months only):** sends **2 change requests** (one per cell), each labelled "[Swap with NAME, day N]", with your reason. Any two people can be chosen. The usual limits apply (not more than 3 days back-dated, not after the month closes for changes).
  - The superior approves or rejects the two requests separately, so check both: approving only one leaves half a swap.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.4.0 – 2026-12-15

### Added
- **"X change request(s) pending" is now clickable.** It counts pending requests across **all months** for the team, so it also shows when the oldest one is in another month (e.g. "oldest: Dec 2026"). Clicking it switches to that month, opens "Pending change requests", scrolls to the oldest request and highlights it for a few seconds.
  - "Oldest" means the request that was submitted first.

### Changed
- "In schedule?" shows **Yes / No** instead of true / false (also in the bulk-upload template; `true`/`false` is still accepted on upload). The stored values are unchanged.
- Team schedule: Requested dates this month, Work hours, Issues to review, Pending change requests and History now **start folded**. Sections you open stay open until you sign out. My schedule and Team view are unchanged.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.3.1 – 2026-12-15

### Changed (speed)
- **Clicking a cell on Team schedule now updates the screen instantly.** The change is saved in the background and the real data is quietly re-read afterwards. If the save fails, an error is shown and the screen goes back to the saved data.
  - Applies to the Shift, Off and request-mark tools (hard off, prefer off, prefer work, lock, clear mark).
- **Loading is faster everywhere.** My schedule, Team view and Team schedule used to fetch their data one query after another (up to 5 round trips in a row). They now fetch everything at the same time, which speeds up opening a tab, changing month, saving the day editor, Auto-generate and Undo.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.3.0 – 2026-12-15

### Added
- **Undo for schedule edits on the Team schedule tab.** Press **Ctrl+Z** (Cmd+Z on Mac), or tap the floating **↶ Undo** button at the bottom-right (works on mobile). The button shows how many steps can be undone and what the next undo will revert (e.g. "AHMAD · 5").
  - Covers: clicking a cell with the Shift / Off tools, the day editor (leave codes, times, outlet) and Auto-generate (restores the whole previous draft for regular staff).
  - Keeps the last 20 steps, one at a time, newest first.
  - Undo is ignored while you are typing in a text box or a dialog is open.

### Limits (by design)
- The undo history is cleared when you change month, switch team or tab, refresh the page, sign out, confirm / unlock the month, or approve / reject a change request. This stops an undo from overwriting something newer.
- Not covered: the request-mark tools (hard off / prefer off / prefer work / lock / clear mark), approving or rejecting change requests, and deleting history. Restoring a request mark would give it a new "marked at" time and change its priority, so those are left alone.
- No Redo yet.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.2.0 – 2026-12-15

### Added
- **Name filter** on the Team schedule tab and the Team view tab: a search box (type part of a name) plus a "Choose people" tick-list (Select all / Clear all). A "Showing X of Y" count and a "Clear filter" button appear while a filter is on.
  - Team schedule: one shared filter controls the schedule grid, Work hours, Requested dates this month and History (approved / rejected).
  - Team view: controls the schedule grid and Requested dates this month.
  - It only changes what is shown. The "Uncovered outlets" row, the ⚠ alerts, Issues to review, Pending change requests and the "All staff" hour totals still use the whole team (the totals row is labelled "(whole team)" while a filter is on).
  - "Order" in Requested dates (#1 of 3) is still worked out across everyone, so ranks do not change when you filter.
  - The filter resets when you switch tab or team. On History, "Delete all shown" (admin) only affects the rows currently shown.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.1.3 – 2026-12-15

### Changed
- The version number now lives only in `index.html` (`APP_VERSION`). It was removed from `config.js`, so a normal release means uploading `index.html` alone.
  If your live `config.js` still has an `APP_VERSION` line, it is ignored and can stay or be deleted.

### Database
- None.

### Files to re-upload
- `index.html`

---

## v2.1.2 – 2026-12-15

### Changed
- Team schedule: hovering the red ⚠ icon under a date now shows which outlet(s) are uncovered that day, the same as hovering the day's cell in the "Uncovered outlets" row at the bottom.

### Database
- None.

### Files to re-upload
- `index.html`, `config.js`

---

## v2.1.1 – 2026-12-15

### Added
- **Collapsible sections in the Team schedule tab.** Click a heading (▾ / ▸) to fold or unfold:
  Requested dates this month, Work hours, Issues to review, Pending change requests, History (approved / rejected).
  - "Issues to review" and "Pending change requests" show their count in the heading, e.g. "Pending change requests (3)", so you can still see what is waiting while folded.
  - All sections start open. Your open/closed choices are kept while you stay signed in (including switching tabs and refreshing) and reset after sign-out.
  - The "Requested dates this month" card on the Team view tab (Rx / locum view) is not collapsible.

### Database
- None.

### Files to re-upload
- `index.html`, `config.js`

---

## v2.1.0 – 2026-12-15

### Added
- **Daily email digest of pending change requests.** Sent every day at 9:00 AM Malaysia time.
  - Each superior receives only their own team's pending requests (Rx name, date, change, reason, days waiting, "on behalf" flag).
  - No email is sent when a team has nothing pending. Admins and locums do not receive it.
  - Recipients come from the Employees tab (role = superior, with a team and login email), so no email list needs maintaining.

### Changed
- Replaces the old optional "instant email per request" setup (`apps_script_email.gs` / `optional_email_alert.sql` were removed from the project; they were never installed).

### Database
- Run `optional-email-alert/daily_digest.sql` once in the Supabase SQL Editor (after deploying `apps_script_digest.gs`).
- Setup steps: `optional-email-alert/SETUP_Daily_Digest.md`.

### Files to re-upload
- `index.html`, `config.js` (version label only; the digest itself runs in Google Apps Script and Supabase, not on your website).

---

## v2.0.1 – 2026-12-15

### Added
- App icon shown to the left of the title on the login card and in the header bar after login.

### Changed
- App name renamed from "Staff Schedule" to **"RX Schedule"** (login card, header, browser tab title, home-screen app name).
- Role **"employee"** is now displayed as **"Rx"** (role dropdown in Employees tab, label next to the user's name in the header, bulk-upload template notes and example row).
  - Display only: the value stored in the database is still `employee`, so no data or permissions changed.
  - Bulk upload accepts either `Rx` or `employee` in the role column.

### Database
- None.

### Files to re-upload
- `index.html`, `config.js`, `manifest.json`, `icon-192.png`

---

## v2.0 – 2026-12-14

### Added
- Version number shown below the Sign in card (outside the card). Set by `APP_VERSION` in `config.js`.
- **Show removed** checkbox on the Outlets, Employees and Teams tabs, with a count of removed items.

### Changed
- Removed outlets / employees / teams are now **hidden by default**. Tick "Show removed" to see them and use Restore.
- The month being viewed is now **shared by My schedule, Team view and Team schedule** and is kept when switching tabs or refreshing the page.
  It resets to the current month after sign-out (including the idle auto sign-out), so the next login opens on the current month.

### Database
- None.

### Files to re-upload
- `index.html`, `config.js`
