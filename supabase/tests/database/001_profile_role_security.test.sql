begin;
select plan(9);

insert into auth.users (id, raw_user_meta_data)
values ('00000000-0000-4000-8000-000000000001',
  '{"full_name":"Role test member","facility":"Test Clinic","role":"Nurse"}'::jsonb);

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-000000000001","role":"authenticated"}', true);

select throws_ok(
  $$update public.profiles set role = 'Admin' where id = '00000000-0000-4000-8000-000000000001'$$,
  '42501', 'Profile roles can only be assigned by a trusted database administrator.',
  'a member cannot promote themselves to Admin'
);
select is(
  (select role from public.profiles where id = '00000000-0000-4000-8000-000000000001'),
  'Nurse', 'the blocked promotion leaves the original role unchanged'
);
select lives_ok(
  $$update public.profiles set full_name = 'Updated member', facility = 'Updated Clinic',
    notifications_enabled = false, theme = 'dark'
    where id = '00000000-0000-4000-8000-000000000001'$$,
  'members can still edit ordinary profile fields'
);
select is(
  (select theme from public.profiles where id = '00000000-0000-4000-8000-000000000001'),
  'dark', 'ordinary profile changes persist'
);
select lives_ok(
  $$update public.profiles set role = 'Nurse' where id = '00000000-0000-4000-8000-000000000001'$$,
  'an update that preserves the role is allowed'
);

delete from public.profiles where id = '00000000-0000-4000-8000-000000000001';
select throws_ok(
  $$insert into public.profiles (id, full_name, facility, role)
    values ('00000000-0000-4000-8000-000000000001', 'Role test member', 'Test Clinic', 'Admin')$$,
  '42501', 'Profile roles can only be assigned by a trusted database administrator.',
  'deleting and recreating a profile cannot grant Admin access'
);
select lives_ok(
  $$insert into public.profiles (id, full_name, facility, role)
    values ('00000000-0000-4000-8000-000000000001', 'Role test member', 'Test Clinic', 'Nurse')$$,
  'a member can still create a non-admin profile'
);

reset role;
select lives_ok(
  $$update public.profiles set role = 'Admin' where id = '00000000-0000-4000-8000-000000000001'$$,
  'a trusted database administrator can assign roles'
);
set local role authenticated;
select throws_ok(
  $$update public.profiles set role = 'Nurse' where id = '00000000-0000-4000-8000-000000000001'$$,
  '42501', 'Profile roles can only be assigned by a trusted database administrator.',
  'even an app Admin must use a trusted server path to change roles'
);

reset role;
select * from finish();
rollback;
