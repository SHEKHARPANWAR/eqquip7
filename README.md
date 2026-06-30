# Syrma SGS Equipment Management System — Fixed & Ready to Deploy

## What to do

1. **Run the corrected SQL schema once**: open `supabase_schema.sql`, copy
   it into your Supabase project's SQL Editor, and click Run. This (re)creates
   the `equipment` table, locks it down with Row Level Security so only
   signed-in users can read or write it, sets up the public `documents`
   storage bucket the same way, and removes the old unused `app_users` table.
2. **Create login accounts in Supabase**: go to **Authentication → Users →
   Add user** in your Supabase dashboard and create an email + password
   account for each person who should have access. There is no self
   sign-up inside the app anymore — accounts only exist if you create them
   here.
   - Optional: to make someone an admin (unlocks admin-only areas in the
     app), set their **User Metadata** to `{ "full_name": "Jane Doe", "role": "Admin" }`
     when creating or editing the user. Anyone without `"role": "Admin"`
     signs in as a standard member.
3. Put `index.html` and `app.js` in your GitHub repo's root (replace your
   existing copies). Commit and push.
4. In GitHub: **Settings → Pages → Source** → branch `main`, folder
   `/ (root)` → Save. Visit your Pages URL after ~1–2 minutes.

Your Supabase project (`oqjotrbrwjqwdevicmec`) and publishable key are
already wired into `app.js` — nothing else to configure.

## What was actually wrong (and is now fixed)

The previous version of this app used a **fake local login system**: email
and password were checked against a list of accounts saved in the
browser's `localStorage`, not against anything in Supabase. That meant:

- Anyone's "account" only existed in their own browser — it didn't sync,
  and creating a user in Supabase's Authentication panel did nothing,
  since the app never checked there.
- A self-registration form let any visitor create their own account
  on the spot, with no approval step.
- The `equipment` table's database permissions allowed **anyone** to read
  or write equipment records directly via the API, logged in or not —
  the login screen wasn't actually protecting the data, only the UI.
- A demo account (`shreyasahu0167@gmail.com` / `password123`) was
  hard-coded to always work, even though nothing on the login screen
  asked Supabase whether that account was real.

**Fixed:**

- **Real authentication** — `handleLoginSubmit` now calls Supabase Auth
  (`supabase.auth.signInWithPassword`) directly. Only accounts that
  actually exist in your Supabase project's Authentication panel can sign
  in.
- **Real session handling** — on page load, the app asks Supabase for
  the current session and restores it if one exists, so refreshing the
  page keeps you logged in. If your session ends (e.g. you sign out in
  another tab), the app notices and returns to the login screen
  automatically.
- **Real logout** — clicking your avatar in the top-right calls
  `supabase.auth.signOut()`, which actually ends the Supabase session
  (not just a local flag), then returns you to the login screen.
- **Self-registration removed** — the "Admin Sign Up" form has been
  disabled, since you asked for accounts to be defined in Supabase only.
  Create accounts in the Supabase dashboard instead.
- **Demo account removed** — no credentials work unless you create them
  yourself in Supabase.
- **Database permissions fixed** — `supabase_schema.sql` now restricts all
  read/write access on the `equipment` table and the `documents` storage
  bucket to `authenticated` users only, via Row Level Security policies.
  This means the login screen is now actually what stands between a
  visitor and your equipment data, not just a UI gate that can be
  bypassed by calling the API directly.
- **Old local user table removed** — `app_users` (used by the previous
  fake login system) is no longer used and is dropped by the schema
  script if it exists from an earlier setup.

## After deploying

Open the site. You'll land on the login screen — no demo bypass, no
guest mode. Sign in with an account you created in Supabase, and you'll
be taken straight into the equipment tracking workspace. Click your
avatar in the top-right at any time to sign out, which ends the real
session and returns you to login.

## Worth knowing

- The in-app "User Management" tab from the old version (for admins to
  add/edit/disable accounts inside the app) has been hidden, since user
  accounts are now managed in Supabase directly rather than through this
  app. The underlying code for that tab is left in place but unreachable,
  in case you want it restored and rewired to Supabase Auth's admin API
  later.
- **File attachments are stored as base64 JSON** in the
  `equipment.documents` column — fine for a moderate number of small
  files, but will bloat your database if people attach many large PDFs.
- Equipment records themselves use the public anon key from the browser,
  protected entirely by the Row Level Security policies in
  `supabase_schema.sql` — this is the standard approach for a static site
  with no backend server.
