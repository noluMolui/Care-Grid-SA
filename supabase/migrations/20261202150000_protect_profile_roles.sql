create or replace function public.protect_profile_role()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if current_user not in ('postgres', 'service_role') then
    if tg_op = 'INSERT' then
      if new.role = 'Admin' then
        raise exception 'Profile roles can only be assigned by a trusted database administrator.'
          using errcode = '42501';
      end if;
    elsif new.role is distinct from old.role then
      raise exception 'Profile roles can only be assigned by a trusted database administrator.'
        using errcode = '42501';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_protect_role on public.profiles;
create trigger profiles_protect_role
  before insert or update on public.profiles
  for each row execute function public.protect_profile_role();
