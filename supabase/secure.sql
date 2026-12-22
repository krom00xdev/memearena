-- SPORTBANTER: only admins can publish, edit or delete. Everyone can still read.
--
-- Before running: in Supabase open Authentication > Users > Add user,
-- enter your email and a strong password, and tick "Auto Confirm User".
-- Then put the same email in the line marked CHANGE THIS and run the whole file.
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

-- 2. Posts. "Restrictive" rules win over any looser rule that already exists.
alter table public.posts enable row level security;

drop policy if exists "sb read posts" on public.posts;
drop policy if exists "sb admin writes" on public.posts;
drop policy if exists "sb lock insert" on public.posts;
drop policy if exists "sb lock update" on public.posts;
drop policy if exists "sb lock delete" on public.posts;

create policy "sb read posts" on public.posts for select using (true);
create policy "sb admin writes" on public.posts for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "sb lock insert" on public.posts as restrictive for insert with check (public.is_admin());
create policy "sb lock update" on public.posts as restrictive for update using (public.is_admin()) with check (public.is_admin());
create policy "sb lock delete" on public.posts as restrictive for delete using (public.is_admin());

grant select on public.posts to anon, authenticated;
grant insert, update, delete on public.posts to authenticated;
revoke insert, update, delete, truncate on public.posts from anon;

-- 3. Uploaded files in the "memes" bucket. Other buckets are not affected.
drop policy if exists "sb admin files" on storage.objects;
drop policy if exists "sb lock file insert" on storage.objects;
drop policy if exists "sb lock file update" on storage.objects;
drop policy if exists "sb lock file delete" on storage.objects;

create policy "sb admin files" on storage.objects for all to authenticated
  using (bucket_id = 'memes' and public.is_admin()) with check (bucket_id = 'memes' and public.is_admin());
create policy "sb lock file insert" on storage.objects as restrictive for insert
  with check (bucket_id <> 'memes' or public.is_admin());
create policy "sb lock file update" on storage.objects as restrictive for update
  using (bucket_id <> 'memes' or public.is_admin()) with check (bucket_id <> 'memes' or public.is_admin());
create policy "sb lock file delete" on storage.objects as restrictive for delete
  using (bucket_id <> 'memes' or public.is_admin());

commit;

select 'Done. Admins: ' || count(*) as result from public.admins;
