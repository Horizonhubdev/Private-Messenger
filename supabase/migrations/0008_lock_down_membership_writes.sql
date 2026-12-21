-- Memberships must only be created by the validated transactional RPC.
-- Direct inserts let a client add arbitrary users to conversations it created.
revoke insert on table public.conversation_members from authenticated;

drop policy if exists "conversation creator can add initial members"
  on public.conversation_members;

-- create_direct_conversation() is SECURITY DEFINER, checks auth.uid(), rejects self-chat,
-- serializes duplicate direct-chat creation, and inserts exactly the two participants.
-- Keep SELECT scoped by the existing membership policy.
