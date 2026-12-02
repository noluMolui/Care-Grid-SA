-- One-time upgrade for hosted databases created from the early CareGrid prototype schema
-- (posts.user_id/content/circle, check_ins.fatigue_score/mood_score/hours_slept,
-- profiles.email/notification_preferences, resources.contact_info).
--
-- Run this BEFORE the files in supabase/migrations. It keeps existing profiles,
-- posts, resources and bookmarks, removes legacy policies and auth triggers, and
-- aligns columns so every migration can then be applied in order.
-- It is safe to run more than once. Fresh databases do not need it.

create extension if not exists pgcrypto;

-- 1. Remove legacy RLS policies and auth.users triggers; the migrations recreate the canonical set.
do $$
declare r record;
begin
  for r in select schemaname, tablename, policyname from pg_policies where schemaname = 'public' loop
    execute format('drop policy %I on %I.%I', r.policyname, r.schemaname, r.tablename);
  end loop;
  for r in select tgname from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal loop
    execute format('drop trigger %I on auth.users', r.tgname);
  end loop;
end
$$;

-- 2. Drop legacy foreign keys on the prototype tables (canonical ones are re-added below).
do $$
declare r record;
begin
  for r in
    select con.conrelid::regclass as tbl, con.conname
    from pg_constraint con
    where con.contype = 'f'
      and con.conrelid in ('public.profiles'::regclass, 'public.posts'::regclass,
                           'public.resources'::regclass, 'public.resource_bookmarks'::regclass)
      and con.confrelid::regclass::text not in ('circles', 'public.circles')
  loop
    execute format('alter table %s drop constraint %I', r.tbl, r.conname);
  end loop;
end
$$;

-- 3. Profiles
do $$
begin
  if not exists (select 1 from information_schema.columns
                 where table_schema = 'public' and table_name = 'profiles' and column_name = 'notifications_enabled') then
    alter table public.profiles add column notifications_enabled boolean not null default true;
    if exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'profiles' and column_name = 'notification_preferences') then
      update public.profiles
      set notifications_enabled = coalesce((notification_preferences ->> 'push')::boolean, true);
    end if;
  end if;
  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'profiles' and column_name = 'email') then
    alter table public.profiles alter column email drop not null;
  end if;
end
$$;

alter table public.profiles add column if not exists phone text;
alter table public.profiles add column if not exists theme text not null default 'system';
alter table public.profiles add column if not exists updated_at timestamptz not null default now();

update public.profiles profile
set role = coalesce(
  (select allowed from unnest(array['Community Health Worker', 'Nurse', 'Clinic Support', 'Facilitator', 'Admin']) allowed
   where lower(allowed) = lower(trim(profile.role))),
  'Community Health Worker')
where profile.role not in ('Community Health Worker', 'Nurse', 'Clinic Support', 'Facilitator', 'Admin');

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'profiles_role_check' and conrelid = 'public.profiles'::regclass) then
    alter table public.profiles add constraint profiles_role_check
      check (role in ('Community Health Worker', 'Nurse', 'Clinic Support', 'Facilitator', 'Admin'));
  end if;
  if not exists (select 1 from pg_constraint where conname = 'profiles_theme_check' and conrelid = 'public.profiles'::regclass) then
    alter table public.profiles add constraint profiles_theme_check check (theme in ('system', 'light', 'dark'));
  end if;
end
$$;

alter table public.profiles
  add constraint profiles_id_fkey foreign key (id) references auth.users(id) on delete cascade not valid;

-- 4. Posts: user_id -> author_id, content -> body, circle -> category
do $$
begin
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'posts' and column_name = 'user_id') then
    alter table public.posts rename column user_id to author_id;
  end if;
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'posts' and column_name = 'content') then
    alter table public.posts rename column content to body;
  end if;
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'posts' and column_name = 'circle') then
    alter table public.posts rename column circle to category;
  end if;
end
$$;

alter table public.posts drop constraint if exists posts_category_check;
update public.posts
set category = case
  when category in ('General', 'Nursing', 'CHW', 'Night Shift Support', 'CHW Community') then category
  when category ilike '%night%' then 'Night Shift Support'
  when category ilike '%chw%' or category ilike '%community%' then 'CHW Community'
  when category ilike '%nurs%' then 'Nursing'
  else 'General'
end;
alter table public.posts alter column category set default 'General';

update public.posts set is_anonymous = false where is_anonymous is null;
alter table public.posts alter column is_anonymous set not null;
alter table public.posts alter column is_anonymous set default true;
alter table public.posts add column if not exists updated_at timestamptz not null default now();

alter table public.posts
  add constraint posts_author_id_fkey foreign key (author_id) references public.profiles(id) on delete cascade not valid;

-- 5. Resources: keep contact_info, add the columns the app reads.
alter table public.resources add column if not exists url text;
alter table public.resources add column if not exists created_by uuid;
alter table public.resources add column if not exists updated_at timestamptz not null default now();
update public.resources set is_published = true where is_published is null;
alter table public.resources alter column is_published set not null;

update public.resources resource
set title = resource.title || ' (' || left(resource.id::text, 8) || ')'
where exists (
  select 1 from public.resources other
  where other.title = resource.title and other.id < resource.id
);
create unique index if not exists resources_title_key on public.resources(title);

alter table public.resources
  add constraint resources_created_by_fkey foreign key (created_by) references public.profiles(id) on delete set null not valid;

-- 6. Resource bookmarks: one bookmark per user and resource.
delete from public.resource_bookmarks bookmark
using public.resource_bookmarks duplicate
where bookmark.user_id = duplicate.user_id
  and bookmark.resource_id = duplicate.resource_id
  and bookmark.ctid > duplicate.ctid;
create unique index if not exists resource_bookmarks_user_resource_key
  on public.resource_bookmarks(user_id, resource_id);

alter table public.resource_bookmarks
  add constraint resource_bookmarks_user_id_fkey foreign key (user_id) references public.profiles(id) on delete cascade not valid;
alter table public.resource_bookmarks
  add constraint resource_bookmarks_resource_id_fkey foreign key (resource_id) references public.resources(id) on delete cascade not valid;

-- 7. Check-ins: the prototype table is replaced by the migration's table. Refuse if it holds data.
do $$
begin
  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'check_ins' and column_name = 'fatigue_score') then
    if exists (select 1 from public.check_ins) then
      raise exception 'Legacy check_ins contains rows; migrate them manually before running this upgrade.';
    end if;
    drop table public.check_ins;
  end if;
end
$$;
