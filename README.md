# Split log

A two-person workout tracker for The Ultimate Workout Split (Volume 1, with Volume 2 switched off by default).
Static web page + a free Supabase database. No accounts: you sign in with a name and a shared group code.

## One-time setup
1. **Supabase:** create a project, open SQL Editor, paste `supabase/schema.sql`, press Run.
2. Open Project Settings > API. Copy the Project URL and the anon / publishable key into `config.js`.
   (Never put the `service_role` key anywhere in this repo.)
3. **GitHub Pages:** Settings > Pages > deploy from the `main` branch, root folder.
4. Open the Pages address, tap "Make a new code", enter your name, and send the address plus code to your partner.

## How sharing works
Every log row is stored under the group code. The table is locked; the page can only read or write through
two database functions that require the code. Anyone with the code can see and edit that group's logs, so use the
generated code and share it only with your partner.

## Files
- `index.html`: the whole app
- `config.js`: Supabase URL and key
- `supabase/schema.sql`: database setup
- `sw.js`, `manifest.webmanifest`, icons: offline use and "add to home screen"
