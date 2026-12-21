-- Initial schema for the Private Messenger prototype.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  messenger_id text not null unique default ('PM-' || upper(substr(encode(gen_random_bytes(8), 'hex'), 1, 10))),
  display_name text not null default 'New user',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint messenger_id_format check (messenger_id ~ '^PM-[A-F0-9]{10}$')
);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.conversation_members (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (conversation_id, user_id)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now(),
  edited_at timestamptz,
  deleted_at timestamptz,
  constraint message_body_length check (char_length(body) between 1 and 10000)
);

create index if not exists messages_conversation_created_idx on public.messages (conversation_id, created_at desc);
create index if not exists conversation_members_user_idx on public.conversation_members (user_id, conversation_id);

alter table public.profiles enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;

-- Profiles are not globally enumerable. Contact lookup will use an exact-ID RPC.
create policy "users can read their own profile"
  on public.profiles for select to authenticated using (auth.uid() = user_id);
create policy "users can insert their own profile"
  on public.profiles for insert to authenticated with check (auth.uid() = user_id);
create policy "users can update their own profile"
  on public.profiles for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "members can read conversations"
  on public.conversations for select to authenticated using (
    exists (select 1 from public.conversation_members cm where cm.conversation_id = conversations.id and cm.user_id = auth.uid())
  );
create policy "authenticated users can create conversations"
  on public.conversations for insert to authenticated with check (created_by = auth.uid());

create policy "members can read membership"
  on public.conversation_members for select to authenticated using (
    user_id = auth.uid() or exists (
      select 1 from public.conversation_members mine
      where mine.conversation_id = conversation_members.conversation_id and mine.user_id = auth.uid()
    )
  );
create policy "conversation creator can add initial members"
  on public.conversation_members for insert to authenticated with check (
    user_id = auth.uid() or exists (
      select 1 from public.conversations c where c.id = conversation_members.conversation_id and c.created_by = auth.uid()
    )
  );

create policy "members can read messages"
  on public.messages for select to authenticated using (
    exists (select 1 from public.conversation_members cm where cm.conversation_id = messages.conversation_id and cm.user_id = auth.uid())
  );
create policy "members can send messages as themselves"
  on public.messages for insert to authenticated with check (
    sender_id = auth.uid() and exists (
      select 1 from public.conversation_members cm where cm.conversation_id = messages.conversation_id and cm.user_id = auth.uid()
    )
  );
create policy "senders can edit their own messages"
  on public.messages for update to authenticated using (sender_id = auth.uid()) with check (sender_id = auth.uid());

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (user_id) values (new.id) on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

grant select, insert, update on public.profiles to authenticated;
grant select, insert on public.conversations to authenticated;
grant select, insert on public.conversation_members to authenticated;
grant select, insert, update on public.messages to authenticated;

-- Messages are not end-to-end encrypted in this prototype.
