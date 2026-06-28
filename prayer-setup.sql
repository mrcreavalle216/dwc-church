-- ============================================================
-- Dominion World Center — Church App
-- Prayer wall database setup
-- Run ONCE in the same Supabase project's SQL Editor.
-- (Reuses app_roles + is_leader() created by the podcast app's setup.)
-- ============================================================

-- Prayer requests submitted by visitors. New requests start as 'pending';
-- a leader approves them to appear on the public prayer wall.
create table if not exists public.prayer_requests (
  id          uuid primary key default gen_random_uuid(),
  created_at  timestamptz not null default now(),
  category    text not null default 'General',
  name        text,                       -- optional; blank = Anonymous
  request     text not null,
  status      text not null default 'pending'  -- 'pending' | 'approved'
);

create index if not exists prayer_status_idx on public.prayer_requests (status, created_at desc);

-- If app_roles / is_leader() don't exist yet (i.e. you didn't run the podcast
-- app setup), uncomment this block to create them:
-- create table if not exists public.app_roles (
--   user_id uuid primary key references auth.users (id) on delete cascade,
--   role    text not null default 'volunteer'
-- );
-- alter table public.app_roles enable row level security;
-- create policy "own role read" on public.app_roles for select using (auth.uid() = user_id);
-- create or replace function public.is_leader() returns boolean
--   language sql security definer stable set search_path = public as $$
--   select exists (select 1 from public.app_roles where user_id = auth.uid() and role = 'leader'); $$;

alter table public.prayer_requests enable row level security;

drop policy if exists "anyone can submit"      on public.prayer_requests;
drop policy if exists "public reads approved"  on public.prayer_requests;
drop policy if exists "leaders read all"       on public.prayer_requests;
drop policy if exists "leaders update"         on public.prayer_requests;
drop policy if exists "leaders delete"         on public.prayer_requests;

-- Anyone (even signed-out visitors) may submit a request, but only as 'pending'.
create policy "anyone can submit" on public.prayer_requests
  for insert to anon, authenticated
  with check (status = 'pending');

-- The public prayer wall shows only approved requests.
create policy "public reads approved" on public.prayer_requests
  for select to anon, authenticated
  using (status = 'approved');

-- Leaders can see everything (including pending) and manage them.
create policy "leaders read all" on public.prayer_requests
  for select to authenticated using (public.is_leader());
create policy "leaders update" on public.prayer_requests
  for update to authenticated using (public.is_leader()) with check (public.is_leader());
create policy "leaders delete" on public.prayer_requests
  for delete to authenticated using (public.is_leader());

-- Reminder: make yourself a leader (once signed in) with:
--   update public.app_roles set role='leader'
--   where user_id = (select id from auth.users where email='you@example.com');
