begin;
select plan(15);

select has_table('public', 'circles', 'peer circles table exists');
select has_table('public', 'circle_memberships', 'circle memberships table exists');
select has_table('public', 'circle_replies', 'circle replies table exists');
select has_column('public', 'posts', 'circle_id', 'posts can belong to a peer circle');
select policies_are('public', 'circles', ARRAY['circles_select_authenticated'], 'circles are readable by authenticated users');
select policies_are('public', 'circle_memberships', ARRAY['circle_memberships_delete_own', 'circle_memberships_insert_own', 'circle_memberships_select_own'], 'circle memberships are owner controlled');
select policies_are('public', 'circle_replies', ARRAY['circle_replies_delete_own', 'circle_replies_insert_member', 'circle_replies_select_authenticated'], 'circle replies have member-only access and owner policies');

insert into auth.users (id, raw_user_meta_data)
values
  ('00000000-0000-4000-8000-000000000101', '{"full_name":"Circle member","facility":"Test Clinic"}'::jsonb),
  ('00000000-0000-4000-8000-000000000102', '{"full_name":"Non member","facility":"Test Clinic"}'::jsonb);

insert into public.circle_memberships (circle_id, user_id)
select id, '00000000-0000-4000-8000-000000000101'
from public.circles
where slug = 'night-shift-support';

insert into public.posts (author_id, body, category, circle_id, is_anonymous)
select '00000000-0000-4000-8000-000000000101',
  'A circle-only discussion', 'General', id, true
from public.circles
where slug = 'night-shift-support';

select set_config('test.circle_id', (select id::text from public.circles where slug = 'night-shift-support'), true);
select set_config('test.post_id', (select id::text from public.posts where body = 'A circle-only discussion'), true);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000102', true);
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-000000000102","role":"authenticated"}', true);
select is(
  (select count(*)::integer from public.posts where body = 'A circle-only discussion'),
  0, 'non-members cannot read circle posts'
);
select throws_ok(
  $$insert into public.posts (author_id, body, category, circle_id, is_anonymous)
    values ('00000000-0000-4000-8000-000000000102', 'Unauthorized circle post', 'General',
      current_setting('test.circle_id')::uuid, true)$$,
  '42501', 'new row violates row-level security policy for table "posts"',
  'non-members cannot create circle posts'
);
select throws_ok(
  $$insert into public.circle_replies (circle_id, post_id, author_id, body)
    values (current_setting('test.circle_id')::uuid, current_setting('test.post_id')::uuid,
      '00000000-0000-4000-8000-000000000102', 'A reply from outside')$$,
  '42501', 'new row violates row-level security policy for table "circle_replies"',
  'non-members cannot reply to circle discussions'
);

reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000101', true);
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-000000000101","role":"authenticated"}', true);
select is(
  (select count(*)::integer from public.posts where body = 'A circle-only discussion'),
  1, 'members can read their circle posts'
);
select lives_ok(
  $$insert into public.posts (author_id, body, category, circle_id, is_anonymous)
    values ('00000000-0000-4000-8000-000000000101', 'A member circle post', 'General',
      current_setting('test.circle_id')::uuid, true)$$,
  'members can create posts in their circle'
);
select lives_ok(
  $$insert into public.circle_replies (circle_id, post_id, author_id, body)
    values (current_setting('test.circle_id')::uuid, current_setting('test.post_id')::uuid,
      '00000000-0000-4000-8000-000000000101', 'A member reply')$$,
  'members can reply to discussions in their circle'
);
select is(
  (select count(*)::integer from public.circle_replies),
  1, 'the reply is persisted'
);

reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000102', true);
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-000000000102","role":"authenticated"}', true);
select is(
  (select count(*)::integer from public.circle_replies),
  0, 'non-members cannot read circle replies'
);

reset role;
select * from finish();
rollback;
