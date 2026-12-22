-- SPORTBANTER: sets up a new, empty Supabase project.
-- Everyone can read posts. Only admins can publish, edit or delete.
--
-- Before running: open Authentication > Users > Add user, enter your email and
-- a strong password, and tick "Auto Confirm User". Then put the same email in
-- the line marked CHANGE THIS and run the whole file in the SQL Editor.
-- It is safe to run more than once.

begin;

-- 1. Who is an admin
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.admins enable row level security;
revoke all on public.admins from anon, authenticated;

do $$
declare
  admin_email text := 'you@example.com';  -- CHANGE THIS
  uid uuid;
begin
  select id into uid from auth.users where lower(email) = lower(trim(admin_email));
  if uid is null then
    raise exception 'No user with email "%". Add it in Authentication > Users first, then put that email in this script.', admin_email;
  end if;
  insert into public.admins (user_id) values (uid) on conflict do nothing;
end $$;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.admins where user_id = (select auth.uid())) $$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- 2. Posts
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  media_url text not null unique check (media_url like 'https://%'),
  type text not null default 'image' check (type in ('image', 'gif', 'video')),
  sport text not null,
  competition text,
  country_code text,
  upvotes integer not null default 0,
  source text,
  created_at timestamptz not null default now()
);
create index if not exists posts_newest on public.posts (created_at desc);
alter table public.posts enable row level security;

revoke all on public.posts from anon, authenticated;
grant select on public.posts to anon, authenticated;
grant insert, update, delete on public.posts to authenticated;
grant select, insert, update, delete on public.posts to service_role;  -- the GitHub fetcher

drop policy if exists "read posts" on public.posts;
drop policy if exists "admins write posts" on public.posts;
create policy "read posts" on public.posts for select using (true);
create policy "admins write posts" on public.posts for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- 3. Uploaded files: public to view, 50 MB limit, pictures and MP4 only
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('memes', 'memes', true, 52428800, array['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'video/mp4'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "admins manage memes files" on storage.objects;
create policy "admins manage memes files" on storage.objects for all to authenticated
  using (bucket_id = 'memes' and public.is_admin())
  with check (bucket_id = 'memes' and public.is_admin());

commit;

select 'Setup done. Admins: ' || count(*) as result from public.admins;
