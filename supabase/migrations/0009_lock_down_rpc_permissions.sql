-- Tighten exposed-schema function and profile permissions.
-- Authenticated clients must not mint profile IDs or create orphan conversations directly.
revoke insert on table public.profiles from authenticated;
drop policy if exists "users can insert their own profile" on public.profiles;

revoke insert on table public.conversations from authenticated;
drop policy if exists "authenticated users can create conversations" on public.conversations;

-- Trigger-only function; it is not a client RPC.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- Internal helper: RLS policies call this for authenticated membership checks.
revoke execute on function public.is_conversation_member(uuid, uuid) from public, anon;
grant execute on function public.is_conversation_member(uuid, uuid) to authenticated;

-- Publicly exposed RPCs require an authenticated JWT; keep execution grants explicit.
revoke execute on function public.find_profile_by_messenger_id(text) from public, anon;
revoke execute on function public.create_direct_conversation(text) from public, anon;
revoke execute on function public.get_my_conversations() from public, anon;
revoke execute on function public.create_call(uuid, text) from public, anon;
revoke execute on function public.accept_call(uuid) from public, anon;
revoke execute on function public.end_call(uuid) from public, anon;

grant execute on function public.find_profile_by_messenger_id(text) to authenticated;
grant execute on function public.create_direct_conversation(text) to authenticated;
grant execute on function public.get_my_conversations() to authenticated;
grant execute on function public.create_call(uuid, text) to authenticated;
grant execute on function public.accept_call(uuid) to authenticated;
grant execute on function public.end_call(uuid) to authenticated;
