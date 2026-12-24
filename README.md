# East Africa Today

Bilingual (English/Kiswahili) news and events portal with Tanzania-first coverage, Supabase database/auth, RSS ingestion, AI-assisted processing, and a single-super-admin dashboard.

## Stack
- Next.js App Router + TypeScript
- Supabase Postgres + Auth + Row Level Security
- OpenAI API for bilingual summaries, categorization and duplicate-aware processing
- Vercel Cron for scheduled ingestion
- RSS feeds (configure only feeds you are permitted to ingest)

## 1. Setup
1. Create a Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL editor.
3. Copy `.env.example` to `.env.local` and fill in the values.
4. Install dependencies: `npm install`
5. Create your admin user in Supabase Auth (Dashboard → Authentication → Users).
6. In SQL editor, grant the user super-admin access:
   `insert into public.admin_users(user_id) values ('YOUR_AUTH_USER_UUID');`
7. Run locally: `npm run dev`

## 2. Configure feeds
Edit `src/lib/feeds.ts`. Use official RSS endpoints or licensed APIs. A source being listed does not imply permission to republish its content. The importer stores source title, canonical URL, short excerpt and attribution; it generates an original summary and does not copy full articles.

## 3. Configure scheduled ingestion
Deploy to Vercel and set `CRON_SECRET`. `vercel.json` schedules `/api/cron/ingest` every 15 minutes. Vercel sends `Authorization: Bearer <CRON_SECRET>`.

## 4. Admin authentication
The dashboard is protected by Supabase Auth and `admin_users` allow-list. Only the single account you add is authorized. Enable MFA in Supabase Auth settings for stronger protection. Never expose service-role or OpenAI keys to the browser.

## 5. Domain / deployment
Deploy the repository to Vercel, add your owned domain under Project → Settings → Domains, then configure the DNS records Vercel provides. Add the production URL to `NEXT_PUBLIC_SITE_URL`.

## 6. Important production checklist
- Add your actual domain and DNS records.
- Add Supabase and OpenAI credentials.
- Confirm each RSS/API provider's terms, attribution rules and commercial republication rights.
- Configure Supabase Auth email, SMTP and MFA.
- Review AI-generated summaries before enabling unattended publication at scale. This starter defaults to `AUTO_PUBLISH=true`; consider a monitored rollout.
- Set backups, monitoring, rate limits and error alerts.
- Events are supported through the admin panel; external event-provider integrations can be added via the same ingestion pattern.

## Supported coverage
Tanzania (primary), Kenya, Uganda, Rwanda, Burundi, South Sudan, Democratic Republic of the Congo, Ethiopia and Somalia. The country list is configurable in `src/lib/countries.ts`.

## Scripts
- `npm run dev`
- `npm run build`
- `npm run start`
- `npm run lint`
