// 1) Copy this file and rename the copy to:  config.js
// 2) Fill in your two Supabase values (Supabase > Project Settings > API).
// 3) Upload config.js to your website, in the SAME folder as index.html. You only do this once.
window.SCHED_CONFIG = {
  SUPABASE_URL: 'https://cshnhmuxnafaeysuuzas.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_8bWarslneXodGjhJsEJmSA_BF5WjAVd',

  APP_VERSION: 'v2.1.1',   // shown below the Sign in card

  // Optional settings (delete the two lines below to use the defaults):
  IDLE_MIN: 5,       // auto sign-out after this many minutes without activity
  MIN_WEEK_H: 44      // alert when a full Mon-Sun week has fewer net hours than this
}
