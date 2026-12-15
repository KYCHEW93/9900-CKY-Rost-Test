# RX Schedule – Changelog

Newest version first. To release a new version: (1) change `APP_VERSION` in `config.js`,
(2) change the fallback in `index.html` (search for `APP_VERSION`), (3) add an entry here.
Version numbering: MAJOR.MINOR.PATCH – e.g. v2.1.0 for a new feature, v2.0.2 for a small fix or wording change.

Legend: **Added** new things · **Changed** existing behaviour · **Fixed** bugs · **Database** SQL to run in Supabase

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
