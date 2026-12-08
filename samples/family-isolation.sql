-- Excerpt from the database tests: one family cannot reach another. Setup omitted.
set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000b1","role":"authenticated"}';
select lives_ok($$ select public.create_family('B', 'Baby B', '2026-11-01') $$, 'a second family opens');
select is((select count(*) from public.families), 1::bigint, 'B sees one family');
select is((select string_agg(display_name, ',') from public.family_members), 'B', 'B sees only its members');
select is((select string_agg(name, ',') from public.babies), 'Baby B', 'B sees only its baby');
select is((select count(*) from public.entries), 0::bigint, 'B sees no entries of A');
select is((select count(*) from public.reminders), 0::bigint, 'B sees no reminders of A');
select is((select count(*) from public.push_subscriptions), 0::bigint, 'B sees no phones of A');
select throws_ok($$ insert into public.entries (id, family_id, baby_id, type, started_at, details, created_by)
  select gen_random_uuid(), family, baby, 'diaper', now(), '{"kind":"wet"}', '00000000-0000-0000-0000-0000000000b1' from a $$,
  '42501', null, 'B cannot write into A');
update public.entries set note = 'changed by B' where id = '10000000-0000-0000-0000-000000000001';
select throws_ok($$ select public.save_reminder('feeding', 'x', 60, null, null, (select reminder from a)) $$, 'P0001', 'not_found', 'B cannot edit a reminder of A');
select throws_ok($$ select public.delete_reminder((select reminder from a)) $$, 'P0001', 'not_found', 'B cannot delete it');
select throws_ok($$ insert into public.reminder_mutes (reminder_id) select reminder from a $$, '42501', null, 'B cannot mute it');
-- ...
