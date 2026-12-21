-- RPCs keep direct-conversation creation atomic and avoid exposing the full profile directory.
-- SECURITY DEFINER functions explicitly validate the caller and return only necessary fields.

create or replace function public.is_conversation_member(p_conversation_id uuid, p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (
    select 1 from public.conversation_members cm
    where cm.conversation_id = p_conversation_id and cm.user_id = p_user_id
  );
$$;

revoke all on function public.is_conversation_member(uuid, uuid) from public;
grant execute on function public.is_conversation_member(uuid, uuid) to authenticated;

drop policy if exists "members can read conversations" on public.conversations;
create policy "members can read conversations"
  on public.conversations for select to authenticated
  using (public.is_conversation_member(conversations.id, auth.uid()));

drop policy if exists "members can read membership" on public.conversation_members;
create policy "members can read membership"
  on public.conversation_members for select to authenticated
  using (user_id = auth.uid() or public.is_conversation_member(conversation_members.conversation_id, auth.uid()));

drop policy if exists "conversation creator can add initial members" on public.conversation_members;
create policy "conversation creator can add initial members"
  on public.conversation_members for insert to authenticated
  with check (user_id = auth.uid() or exists (
    select 1 from public.conversations c
    where c.id = conversation_members.conversation_id and c.created_by = auth.uid()
  ));

drop policy if exists "members can read messages" on public.messages;
create policy "members can read messages"
  on public.messages for select to authenticated
  using (public.is_conversation_member(messages.conversation_id, auth.uid()));

drop policy if exists "members can send messages as themselves" on public.messages;
create policy "members can send messages as themselves"
  on public.messages for insert to authenticated
  with check (sender_id = auth.uid() and public.is_conversation_member(messages.conversation_id, auth.uid()));

drop policy if exists "senders can edit their own messages" on public.messages;
create policy "senders can edit their own messages"
  on public.messages for update to authenticated
  using (sender_id = auth.uid() and public.is_conversation_member(messages.conversation_id, auth.uid()))
  with check (sender_id = auth.uid() and public.is_conversation_member(messages.conversation_id, auth.uid()));

create or replace function public.find_profile_by_messenger_id(p_messenger_id text)
returns table(messenger_id text, display_name text, avatar_url text)
language plpgsql
stable
security definer
set search_path = pg_catalog, public
as $$
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;
  if length(trim(coalesce(p_messenger_id, ''))) < 4 or length(trim(p_messenger_id)) > 32 then
    return;
  end if;
  return query
    select p.messenger_id, p.display_name, p.avatar_url
    from public.profiles p
    where p.messenger_id = upper(trim(p_messenger_id))
    limit 1;
end;
$$;

create or replace function public.create_direct_conversation(p_target_messenger_id text)
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_actor uuid := auth.uid();
  v_target uuid;
  v_conversation uuid;
  v_lock_key bigint;
begin
  if v_actor is null then raise exception 'Authentication required'; end if;
  select p.user_id into v_target
    from public.profiles p
    where p.messenger_id = upper(trim(coalesce(p_target_messenger_id, '')))
    limit 1;
  if v_target is null then raise exception 'Messenger ID not found'; end if;
  if v_target = v_actor then raise exception 'You cannot start a chat with yourself'; end if;

  v_lock_key := hashtextextended(
    least(v_actor::text, v_target::text) || ':' || greatest(v_actor::text, v_target::text), 0
  );
  perform pg_advisory_xact_lock(v_lock_key);

  select mine.conversation_id into v_conversation
  from public.conversation_members mine
  join public.conversation_members peer on peer.conversation_id = mine.conversation_id
  where mine.user_id = v_actor and peer.user_id = v_target
    and (select count(*) from public.conversation_members cm where cm.conversation_id = mine.conversation_id) = 2
  limit 1;

  if v_conversation is not null then return v_conversation; end if;

  insert into public.conversations(created_by) values (v_actor) returning id into v_conversation;
  insert into public.conversation_members(conversation_id, user_id)
    values (v_conversation, v_actor), (v_conversation, v_target);
  return v_conversation;
end;
$$;

create or replace function public.get_my_conversations()
returns table(
  conversation_id uuid,
  peer_messenger_id text,
  peer_display_name text,
  last_message text,
  last_message_at timestamptz
)
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select mine.conversation_id,
         peer_profile.messenger_id,
         peer_profile.display_name,
         latest.body,
         coalesce(latest.created_at, c.created_at)
  from public.conversation_members mine
  join public.conversations c on c.id = mine.conversation_id
  join public.conversation_members peer
    on peer.conversation_id = mine.conversation_id and peer.user_id <> auth.uid()
  join public.profiles peer_profile on peer_profile.user_id = peer.user_id
  left join lateral (
    select m.body, m.created_at
    from public.messages m
    where m.conversation_id = mine.conversation_id and m.deleted_at is null
    order by m.created_at desc
    limit 1
  ) latest on true
  where mine.user_id = auth.uid()
  order by coalesce(latest.created_at, c.created_at) desc;
$$;

revoke all on function public.find_profile_by_messenger_id(text) from public;
revoke all on function public.create_direct_conversation(text) from public;
revoke all on function public.get_my_conversations() from public;
grant execute on function public.find_profile_by_messenger_id(text) to authenticated;
grant execute on function public.create_direct_conversation(text) to authenticated;
grant execute on function public.get_my_conversations() to authenticated;
