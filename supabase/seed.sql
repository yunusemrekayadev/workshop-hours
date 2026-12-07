insert into public.equipment (id, kind) values
  ('laser-cutter', 'laser'),
  ('3d-printer', 'printer'),
  ('assembly-bench', 'bench')
on conflict (id) do nothing;
