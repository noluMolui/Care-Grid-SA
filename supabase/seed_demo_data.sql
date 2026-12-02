-- Run after at least one authenticated user has signed up.
-- This helper is safe to run repeatedly.

insert into public.resources (title, category, description, url, is_published)
values
  (
    'SADAG Healthcare Worker Support Line',
    'Mental Health',
    'Confidential counselling and referral support for South African healthcare workers.',
    'tel:0800212223',
    true
  ),
  (
    'Workplace Wellness Helpline',
    'Burnout',
    'Practical support for burnout, compassion fatigue, workload pressure, and recovery planning.',
    null,
    true
  ),
  (
    'Trauma Support for Healthcare Workers',
    'Mental Health',
    'Grounding and trauma-informed support after difficult clinical events or patient loss.',
    null,
    true
  ),
  (
    'Healthcare Worker Legal Rights',
    'Legal Rights',
    'Confidential guidance on workplace rights, reporting pathways, and professional protection.',
    null,
    true
  ),
  (
    'Night Shift Safety and De-escalation',
    'Safety',
    'A practical safety and de-escalation guide for overnight and high-pressure clinical teams.',
    null,
    true
  )
on conflict (title) do update
set category = excluded.category,
    description = excluded.description,
    url = excluded.url,
    is_published = excluded.is_published,
    updated_at = now();

do $$
begin
  if not exists (select 1 from public.profiles) then
    raise notice 'No profile exists yet; demo posts were skipped. Sign up one user and rerun this seed.';
  end if;
end;
$$;

with demo_author as (
  select id
  from public.profiles
  order by created_at
  limit 1
)
insert into public.circle_memberships (circle_id, user_id)
select circles.id, demo_author.id
from demo_author
cross join public.circles
on conflict (circle_id, user_id) do nothing;

with demo_author as (
  select id
  from public.profiles
  order by created_at
  limit 1
)
insert into public.posts (author_id, body, category, circle_id, is_anonymous)
select demo_author.id, demo.body, demo.category, circles.id, true
from demo_author
cross join (
  values
    (
      'After three consecutive night shifts, what helps you reset before the next handover? Sharing small routines that have worked for our team.',
      'Night Shift Support'::text,
      'night-shift-support'::text
    ),
    (
      'CHW teams: how are you protecting short breaks when the outreach list keeps growing? Looking for realistic ideas that work in busy clinics.',
      'CHW Community'::text,
      'chw-community'::text
    ),
    (
      'A difficult case stayed with me after my shift today. I am grateful for peer spaces where we can debrief without judgement or patient-identifying details.',
      'Nursing'::text,
      'nursing-peer-support'::text
    )
) as demo(body, category, circle_slug)
join public.circles on circles.slug = demo.circle_slug
where not exists (
  select 1
  from public.posts existing
  where existing.body = demo.body
);

with demo_author as (
  select id
  from public.profiles
  order by created_at
  limit 1
),
demo_post as (
  select id, circle_id
  from public.posts
  where body = 'After three consecutive night shifts, what helps you reset before the next handover? Sharing small routines that have worked for our team.'
  limit 1
)
insert into public.circle_replies (circle_id, post_id, author_id, body, is_anonymous)
select demo_post.circle_id, demo_post.id, demo_author.id,
  'A short wind-down routine and checking in with a colleague has helped our team.',
  true
from demo_author
cross join demo_post
where not exists (
  select 1
  from public.circle_replies existing
  where existing.post_id = demo_post.id
    and existing.body = 'A short wind-down routine and checking in with a colleague has helped our team.'
);
