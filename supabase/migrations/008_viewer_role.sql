-- Ny roll: läsare (viewer). Får logga in och se statistik, men inte ändra något.
alter table public.editors drop constraint editors_role_check;
alter table public.editors add constraint editors_role_check check (role in ('super','kommun','editor','viewer'));

-- Lag får ändras av alla roller utom läsare.
create or replace function private.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from auth.users u
    join public.editors e on e.email = lower(u.email)
    where u.id = (select auth.uid()) and u.email_confirmed_at is not null
      and e.role in ('super','kommun','editor')
  );
$$;

-- Pass och öppettider: super och kommun överallt, planerare i sina hallar, läsare aldrig.
create or replace function private.can_edit_rink(p_rink uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from auth.users u join public.editors e on e.email = lower(u.email)
    where u.id = (select auth.uid()) and u.email_confirmed_at is not null
      and (e.role in ('super','kommun') or (e.role = 'editor' and p_rink = any(e.rink_ids)))
  );
$$;
