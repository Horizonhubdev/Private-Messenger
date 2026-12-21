create table if not exists public.call_sessions (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  initiator_id uuid not null references auth.users(id) on delete cascade,
  callee_id uuid not null references auth.users(id) on delete cascade,
  media_kind text not null check (media_kind in ('audio', 'video')),
  status text not null default 'ringing' check (status in ('ringing', 'accepted', 'ended', 'rejected', 'missed')),
  created_at timestamptz not null default now(),
  ended_at timestamptz,
  constraint call_participants_differ check (initiator_id <> callee_id)
);

create table if not exists public.call_signals (
  id uuid primary key default gen_random_uuid(),
  call_id uuid not null references public.call_sessions(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  signal_kind text not null check (signal_kind in ('offer', 'answer', 'ice', 'end')),
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists call_sessions_callee_status_idx on public.call_sessions(callee_id, status, created_at desc);
create index if not exists call_signals_call_created_idx on public.call_signals(call_id, created_at);

alter table public.call_sessions enable row level security;
alter table public.call_signals enable row level security;

create policy "participants can read calls" on public.call_sessions
  for select to authenticated
  using (initiator_id = auth.uid() or callee_id = auth.uid());

create policy "participants can read call signals" on public.call_signals
  for select to authenticated
  using (exists (
    select 1 from public.call_sessions cs
    where cs.id = call_signals.call_id
      and (cs.initiator_id = auth.uid() or cs.callee_id = auth.uid())
  ));

create policy "participants can send call signals" on public.call_signals
  for insert to authenticated
  with check (sender_id = auth.uid() and exists (
    select 1 from public.call_sessions cs
    where cs.id = call_signals.call_id
      and (cs.initiator_id = auth.uid() or cs.callee_id = auth.uid())
  ));

create or replace function public.create_call(p_conversation_id uuid, p_media_kind text)
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_actor uuid := auth.uid();
  v_callee uuid;
  v_call_id uuid;
begin
  if v_actor is null then raise exception 'Authentication required'; end if;
  if p_media_kind not in ('audio', 'video') then raise exception 'Invalid call type'; end if;
  if not public.is_conversation_member(p_conversation_id, v_actor) then raise exception 'Not a conversation member'; end if;

  select cm.user_id into v_callee
  from public.conversation_members cm
  where cm.conversation_id = p_conversation_id and cm.user_id <> v_actor
  limit 1;
  if v_callee is null then raise exception 'No other participant found'; end if;

  insert into public.call_sessions(conversation_id, initiator_id, callee_id, media_kind)
  values (p_conversation_id, v_actor, v_callee, p_media_kind)
  returning id into v_call_id;
  return v_call_id;
end;
$$;

create or replace function public.accept_call(p_call_id uuid)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  update public.call_sessions
    set status = 'accepted'
    where id = p_call_id and callee_id = auth.uid() and status = 'ringing';
  return found;
end;
$$;

create or replace function public.end_call(p_call_id uuid)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  update public.call_sessions
    set status = 'ended', ended_at = now()
    where id = p_call_id
      and (initiator_id = auth.uid() or callee_id = auth.uid())
      and status in ('ringing', 'accepted');
  return found;
end;
$$;

revoke all on function public.create_call(uuid, text) from public;
revoke all on function public.accept_call(uuid) from public;
revoke all on function public.end_call(uuid) from public;
grant execute on function public.create_call(uuid, text) to authenticated;
grant execute on function public.accept_call(uuid) to authenticated;
grant execute on function public.end_call(uuid) to authenticated;
grant select on public.call_sessions to authenticated;
grant select, insert on public.call_signals to authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'call_sessions') then
      alter publication supabase_realtime add table public.call_sessions;
    end if;
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'call_signals') then
      alter publication supabase_realtime add table public.call_signals;
    end if;
  end if;
end;
$$;
