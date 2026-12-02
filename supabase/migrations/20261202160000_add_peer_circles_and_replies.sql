create table if not exists public.circles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (char_length(slug) between 2 and 80),
  name text not null unique check (char_length(name) between 2 and 120),
  description text not null check (char_length(description) between 2 and 500),
  created_at timestamptz not null default now()
);

insert into public.circles (slug, name, description)
values
  ('night-shift-support', 'Night Shift Support', 'A peer space for night-shift teams to share practical ways to recover and support one another.'),
  ('chw-community', 'CHW Community', 'A community space for community health workers to share experiences and support.'),
  ('nursing-peer-support', 'Nursing Peer Support', 'A confidential peer space for nurses to debrief demanding clinical work.')
on conflict (slug) do update
set name = excluded.name,
    description = excluded.description;

alter table public.posts
  add column if not exists circle_id uuid references public.circles(id) on delete restrict;

update public.posts post
set circle_id = circle.id
from public.circles circle
where post.circle_id is null
  and (
    (post.category = 'Night Shift Support' and circle.slug = 'night-shift-support')
    or (post.category = 'CHW Community' and circle.slug = 'chw-community')
    or (post.category = 'Nursing' and circle.slug = 'nursing-peer-support')
  );

create table if not exists public.circle_memberships (
  circle_id uuid not null references public.circles(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (circle_id, user_id)
);

create unique index if not exists posts_id_circle_id_key on public.posts (id, circle_id);

create table if not exists public.circle_replies (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.circles(id) on delete cascade,
  post_id uuid not null,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  is_anonymous boolean not null default true,
  created_at timestamptz not null default now(),
  constraint circle_replies_post_circle_fkey
    foreign key (post_id, circle_id)
    references public.posts (id, circle_id)
    on delete cascade
);

alter table public.circles enable row level security;
alter table public.circle_memberships enable row level security;
alter table public.circle_replies enable row level security;

grant select on public.circles to authenticated;
grant select, insert, delete on public.circle_memberships to authenticated;
grant select, insert, delete on public.circle_replies to authenticated;
grant select, insert, update, delete on public.posts to authenticated;

create policy "circles_select_authenticated" on public.circles for select to authenticated
using (true);

create policy "circle_memberships_select_own" on public.circle_memberships for select to authenticated
using (user_id = (select auth.uid()));
create policy "circle_memberships_insert_own" on public.circle_memberships for insert to authenticated
with check (user_id = (select auth.uid()));
create policy "circle_memberships_delete_own" on public.circle_memberships for delete to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "posts_select_authenticated" on public.posts;
create policy "posts_select_authenticated" on public.posts for select to authenticated
using (
  circle_id is null
  or exists (
    select 1 from public.circle_memberships membership
    where membership.circle_id = posts.circle_id
      and membership.user_id = (select auth.uid())
  )
);

drop policy if exists "posts_insert_own" on public.posts;
create policy "posts_insert_own" on public.posts for insert to authenticated
with check (
  author_id = (select auth.uid())
  and (
    circle_id is null
    or exists (
      select 1 from public.circle_memberships membership
      where membership.circle_id = posts.circle_id
        and membership.user_id = (select auth.uid())
    )
  )
);

drop policy if exists "posts_update_own" on public.posts;
create policy "posts_update_own" on public.posts for update to authenticated
using (author_id = (select auth.uid()) or public.is_admin())
with check (
  (author_id = (select auth.uid()) or public.is_admin())
  and (
    circle_id is null
    or public.is_admin()
    or exists (
      select 1 from public.circle_memberships membership
      where membership.circle_id = posts.circle_id
        and membership.user_id = (select auth.uid())
    )
  )
);

create policy "circle_replies_select_authenticated" on public.circle_replies for select to authenticated
using (
  exists (
    select 1 from public.circle_memberships membership
    where membership.circle_id = circle_replies.circle_id
      and membership.user_id = (select auth.uid())
  )
);
create policy "circle_replies_insert_member" on public.circle_replies for insert to authenticated
with check (
  author_id = (select auth.uid())
  and exists (
    select 1
    from public.circle_memberships membership
    where membership.circle_id = circle_replies.circle_id
      and membership.user_id = (select auth.uid())
  )
);
create policy "circle_replies_delete_own" on public.circle_replies for delete to authenticated
using (author_id = (select auth.uid()) or public.is_admin());

