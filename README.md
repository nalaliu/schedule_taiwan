# Schedule Taiwan — Cloud collaboration version

Static frontend for GitHub Pages, using Supabase Auth, Postgres and Realtime. Team members sign in and work on one shared schedule. Changes are saved to the cloud and pushed to other connected browsers.

## 1. Create and configure Supabase

1. Create a Supabase project at https://supabase.com/.
2. Open **SQL Editor** and run `supabase_schema.sql`.
3. Run `seed_schedule.sql` once to import the schedule snapshot that was embedded in the original HTML. The import uses `ON CONFLICT DO NOTHING`, so rerunning it will not overwrite later edits.
4. Open **Project Settings → API** (or **Data API**) and copy the Project URL and the anon/public key.
5. Copy `config.example.js` to `config.js`; enter the URL and anon/public key. Never use the `service_role` secret in browser code.
6. In **Authentication → Settings**, disable public sign-ups. In **Authentication → Users**, create an account for each colleague and send them their login details securely.

## 2. Publish on GitHub Pages

1. Create a **Private** GitHub repository (recommended because the schedule contains employee names and internal project/system identifiers).
2. Upload the project files to the repository root, including your local `config.js`. `config.js` is git-ignored by default; if you want GitHub Pages to receive it, either remove that ignore line before committing or add the file explicitly. The Supabase anon/public key is designed for browser use; database access is protected by Auth and Row Level Security.
3. In **Settings → Pages**, choose **Deploy from a branch**, branch `main`, folder `/(root)`, then Save.
4. Open the Pages URL and sign in.

## 3. Access control and security

- The browser only contains the Supabase anon/public key, never the service-role key.
- RLS permits database access only to authenticated users. Disable public sign-ups and create accounts for approved colleagues.
- This starter configuration gives every authenticated team member read/write access. It does not yet implement per-user roles or audit approval.
- Keep the GitHub repository private: HTML/JS and SQL seed data can expose project names and staff names even though database rows are protected by RLS.
- For production, enable MFA and configure Supabase backups.

## 4. Local preview

Serve this folder using any static web server (for example `python -m http.server 8000`) and open `http://localhost:8000`. `file://` preview may not work correctly with authentication redirects. Add the local URL and deployed Pages URL to Supabase **Authentication → URL Configuration → Site URL / Redirect URLs**.

## Files

- `index.html` — schedule app and Supabase login/realtime client
- `config.example.js` — configuration template; copy to `config.js`
- `supabase_schema.sql` — database table, RLS policies and Realtime setup
- `seed_schedule.sql` — original schedule snapshot import
