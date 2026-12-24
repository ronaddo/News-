create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.sources (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  country text not null default 'Tanzania',
  feed_url text not null unique,
  language text not null default 'en',
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  source_id uuid references public.sources(id) on delete set null,
  source_name text not null,
  source_url text not null unique,
  title_original text not null,
  title_en text,
  title_sw text,
  summary_en text,
  summary_sw text,
  content_excerpt text,
  category text not null default 'General',
  country text not null default 'Tanzania',
  language text not null default 'en',
  published_at timestamptz,
  status text not null default 'published' check (status in ('draft','published','archived')),
  ai_processed boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists articles_public_idx on public.articles(status, published_at desc);
create index if not exists articles_country_idx on public.articles(country, category);

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title_en text not null,
  title_sw text,
  description_en text,
  description_sw text,
  venue text,
  city text,
  country text not null default 'Tanzania',
  starts_at timestamptz not null,
  ends_at timestamptz,
  source_url text,
  status text not null default 'published' check (status in ('draft','published','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.ingestion_logs (
  id uuid primary key default gen_random_uuid(),
  source_name text,
  status text not null,
  message text,
  items_found integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.sources enable row level security;
alter table public.articles enable row level security;
alter table public.events enable row level security;
alter table public.ingestion_logs enable row level security;


-- SECURITY DEFINER avoids recursive RLS when checking the admin allow-list.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

create policy "admins read admin list" on public.admin_users for select to authenticated
using (public.is_admin());

create policy "public read enabled sources" on public.sources for select to anon, authenticated using (enabled = true);
create policy "admins manage sources" on public.sources for all to authenticated
using (public.is_admin()) with check (public.is_admin());

create policy "public read published articles" on public.articles for select to anon, authenticated using (status = 'published');
create policy "admins manage articles" on public.articles for all to authenticated
using (public.is_admin()) with check (public.is_admin());

create policy "public read published events" on public.events for select to anon, authenticated using (status = 'published');
create policy "admins manage events" on public.events for all to authenticated
using (public.is_admin()) with check (public.is_admin());

create policy "admins read ingestion logs" on public.ingestion_logs for select to authenticated
using (public.is_admin());

-- Service role is used only by server-side scheduled ingestion.
