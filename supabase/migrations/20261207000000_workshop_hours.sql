create extension if not exists btree_gist with schema extensions;

create table public.equipment (
  id text primary key,
  kind text not null check (kind in ('laser', 'printer', 'bench')),
  active boolean not null default true
);

create table public.reservations (
  id uuid primary key default gen_random_uuid(),
  equipment_id text not null references public.equipment(id),
  member_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  check (ends_at - starts_at in (interval '30 minutes', interval '60 minutes', interval '90 minutes')),
  constraint reservations_equipment_time_excl exclude using gist (
    equipment_id with =,
    tstzrange(starts_at, ends_at, '[)') with &&
  )
);

create index reservations_member_start_idx on public.reservations (member_id, starts_at);

alter table public.equipment enable row level security;
alter table public.reservations enable row level security;
revoke all on public.equipment, public.reservations from public, anon, authenticated;

grant select on public.equipment to authenticated;
grant select, delete on public.reservations to authenticated;
grant insert (equipment_id, starts_at, ends_at) on public.reservations to authenticated;

create policy equipment_read on public.equipment for select
  to authenticated using (true);
create policy reservation_read on public.reservations for select
  to authenticated using (member_id = (select auth.uid()));
create policy reservation_create on public.reservations for insert
  to authenticated with check (
    member_id = (select auth.uid())
    and exists (select 1 from public.equipment e where e.id = equipment_id and e.active)
    and starts_at > now()
    and (starts_at at time zone 'Europe/Istanbul')::date
      between (now() at time zone 'Europe/Istanbul')::date
          and (now() at time zone 'Europe/Istanbul')::date + 13
    and (starts_at at time zone 'Europe/Istanbul')::date =
        (ends_at at time zone 'Europe/Istanbul')::date
    and (starts_at at time zone 'Europe/Istanbul')::time >= time '09:00'
    and (ends_at at time zone 'Europe/Istanbul')::time <= time '18:00'
    and extract(minute from starts_at at time zone 'Europe/Istanbul') in (0, 30)
    and extract(second from starts_at) = 0
  );
create policy reservation_cancel on public.reservations for delete
  to authenticated using (member_id = (select auth.uid()) and starts_at > now());

create function public.equipment_busy(p_equipment_id text, p_day date)
returns table (starts_at timestamptz, ends_at timestamptz)
language sql
security definer
stable
set search_path = ''
as $$
  select r.starts_at, r.ends_at
  from public.reservations r
  where (select auth.uid()) is not null
    and p_day between (now() at time zone 'Europe/Istanbul')::date
                  and (now() at time zone 'Europe/Istanbul')::date + 13
    and r.equipment_id = p_equipment_id
    and exists (select 1 from public.equipment e where e.id = p_equipment_id and e.active)
    and tstzrange(r.starts_at, r.ends_at, '[)') && tstzrange(
      (p_day + time '09:00') at time zone 'Europe/Istanbul',
      (p_day + time '18:00') at time zone 'Europe/Istanbul',
      '[)'
    )
  order by r.starts_at;
$$;

revoke all on function public.equipment_busy(text, date) from public, anon, authenticated;
grant execute on function public.equipment_busy(text, date) to authenticated;
