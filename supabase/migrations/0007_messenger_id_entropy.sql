-- Increase newly issued Messenger IDs to 80 bits while preserving existing 40-bit IDs.
-- This is safe for installations that have already issued legacy IDs.
alter table public.profiles alter column messenger_id
  set default ('PM-' || upper(encode(gen_random_bytes(10), 'hex')));

alter table public.profiles drop constraint if exists messenger_id_format;
alter table public.profiles add constraint messenger_id_format
  check (messenger_id ~ '^PM-(?:[A-F0-9]{10}|[A-F0-9]{20})$');

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_messenger_id text;
begin
  v_messenger_id := new.raw_user_meta_data ->> 'messenger_id';
  if v_messenger_id is not null
     and v_messenger_id ~ '^PM-(?:[A-F0-9]{10}|[A-F0-9]{20})$' then
    insert into public.profiles (user_id, messenger_id)
    values (new.id, v_messenger_id)
    on conflict (user_id) do nothing;
  else
    insert into public.profiles (user_id)
    values (new.id)
    on conflict (user_id) do nothing;
  end if;
  return new;
end;
$$;
