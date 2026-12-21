-- Prevent clients from changing generated identity IDs and grant the registration Edge Function access to its rate-limit table.
revoke update on public.profiles from authenticated;
grant update(display_name, avatar_url, updated_at) on public.profiles to authenticated;
grant select, insert, delete on public.registration_attempts to service_role;
grant usage, select on sequence public.registration_attempts_id_seq to service_role;
