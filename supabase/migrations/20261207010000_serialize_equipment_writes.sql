create schema if not exists workshop_private;
revoke all on schema workshop_private from public, anon, authenticated;

create function workshop_private.lock_equipment_for_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Serialize inserts on one machine before the exclusion index checks them.
  perform 1 from public.equipment where id = new.equipment_id for no key update;
  return new;
end;
$$;

revoke all on function workshop_private.lock_equipment_for_insert()
  from public, anon, authenticated;

create trigger reservations_lock_equipment
before insert on public.reservations
for each row execute function workshop_private.lock_equipment_for_insert();
