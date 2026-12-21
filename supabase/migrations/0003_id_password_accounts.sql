-- Bind a server-generated Messenger ID to the Auth user created by the register Edge Function.
-- The function uses the Supabase service role, which must never be shipped to a client.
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
  if v_messenger_id is not null and v_messenger_id ~ '^PM-[A-F0-9]{10}$' then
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
