begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(12);

insert into auth.users (id, email) values
  ('10000000-0000-4000-8000-000000000001', 'first-sql@example.test'),
  ('10000000-0000-4000-8000-000000000002', 'second-sql@example.test');

create function pg_temp.tomorrow_at(hour integer, minute integer default 0)
returns timestamptz
language sql
stable
as $$
  select ((now() at time zone 'Europe/Istanbul')::date + 1 +
    make_time(hour, minute, 0)) at time zone 'Europe/Istanbul';
$$;

set local role anon;
select throws_ok($q$select id from public.equipment$q$, '42501', null,
  'guests cannot read the member catalogue');
select throws_ok($q$select * from public.equipment_busy('laser-cutter', current_date)$q$,
  '42501', null, 'guests cannot read busy times');

set local role authenticated;
set local request.jwt.claim.sub = '10000000-0000-4000-8000-000000000001';

select lives_ok($q$
  insert into public.reservations (equipment_id, starts_at, ends_at)
    values ('laser-cutter', pg_temp.tomorrow_at(9), pg_temp.tomorrow_at(10))
$q$, 'a member can book a valid window');

select lives_ok($q$
  insert into public.reservations (equipment_id, starts_at, ends_at)
    values ('laser-cutter', pg_temp.tomorrow_at(10), pg_temp.tomorrow_at(11))
$q$, 'adjacent half-open intervals are allowed');

select throws_ok($q$
  insert into public.reservations (equipment_id, starts_at, ends_at)
    values ('laser-cutter', pg_temp.tomorrow_at(9, 15), pg_temp.tomorrow_at(9, 45))
$q$, '42501', null, 'off-grid starts fail the insert policy');

select throws_ok($q$
  insert into public.reservations (equipment_id, starts_at, ends_at)
    values ('laser-cutter', pg_temp.tomorrow_at(17, 30), pg_temp.tomorrow_at(19))
$q$, '42501', null, 'reservations must end by closing time');

set local request.jwt.claim.sub = '10000000-0000-4000-8000-000000000002';

select is((select count(*) from public.reservations), 0::bigint,
  'another member cannot read the reservation rows');
select results_eq($q$
  select * from public.equipment_busy('laser-cutter',
    ((now() at time zone 'Europe/Istanbul')::date + 1))
$q$, $e$
  values (pg_temp.tomorrow_at(9), pg_temp.tomorrow_at(10)),
         (pg_temp.tomorrow_at(10), pg_temp.tomorrow_at(11))
$e$, 'busy times expose only start and end');

select throws_ok($q$
  insert into public.reservations (equipment_id, starts_at, ends_at)
    values ('laser-cutter', pg_temp.tomorrow_at(9, 30), pg_temp.tomorrow_at(10, 30))
$q$, '23P01', null, 'another member cannot overlap the same equipment');

select lives_ok($q$
  insert into public.reservations (equipment_id, starts_at, ends_at)
    values ('3d-printer', pg_temp.tomorrow_at(9), pg_temp.tomorrow_at(10))
$q$, 'another machine can be booked at the same time');

select is_empty($q$
  delete from public.reservations where equipment_id = 'laser-cutter' returning id
$q$, 'another member cannot cancel somebody else’s reservation');

set local request.jwt.claim.sub = '10000000-0000-4000-8000-000000000001';
with removed as (
    delete from public.reservations where equipment_id = 'laser-cutter' returning id
)
select is((select count(*) from removed), 2::bigint, 'members can cancel their own future reservations');

select * from finish();
rollback;
