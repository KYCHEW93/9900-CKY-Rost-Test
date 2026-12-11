// 1) Copy this file and rename the copy to:  config.js
// 2) Fill in your two Supabase values (Supabase > Project Settings > API).
// 3) Upload config.js to your website, in the SAME folder as index.html. You only do this once.
window.SCHED_CONFIG = {
  SUPABASE_URL: 'https://YOUR-PROJECT.supabase.co',
  SUPABASE_ANON_KEY: 'YOUR-ANON-PUBLIC-KEY',

  // Optional settings (delete the two lines below to use the defaults):
  IDLE_MIN: 10,       // auto sign-out after this many minutes without activity
  MIN_WEEK_H: 44      // alert when a full Mon-Sun week has fewer net hours than this
}
