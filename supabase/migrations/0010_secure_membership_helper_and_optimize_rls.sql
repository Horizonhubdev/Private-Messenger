-- Make the membership helper safe for authenticated RPC callers and avoid per-row auth.uid() evaluation in RLS.
CREATE OR REPLACE FUNCTION public.is_conversation_member(p_conversation_id uuid, p_user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT auth.uid() IS NOT NULL
     AND p_user_id = auth.uid()
     AND EXISTS (
       SELECT 1
       FROM public.conversation_members cm
       WHERE cm.conversation_id = p_conversation_id
         AND cm.user_id = p_user_id
     );
$function$;

DROP POLICY IF EXISTS "participants can read calls" ON public.call_sessions;
CREATE POLICY "participants can read calls" ON public.call_sessions
  FOR SELECT TO authenticated
  USING (initiator_id = (SELECT auth.uid()) OR callee_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "participants can read call signals" ON public.call_signals;
CREATE POLICY "participants can read call signals" ON public.call_signals
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM public.call_sessions cs
    WHERE cs.id = call_signals.call_id
      AND (cs.initiator_id = (SELECT auth.uid()) OR cs.callee_id = (SELECT auth.uid()))
  ));

DROP POLICY IF EXISTS "participants can send call signals" ON public.call_signals;
CREATE POLICY "participants can send call signals" ON public.call_signals
  FOR INSERT TO authenticated
  WITH CHECK (
    sender_id = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1 FROM public.call_sessions cs
      WHERE cs.id = call_signals.call_id
        AND (cs.initiator_id = (SELECT auth.uid()) OR cs.callee_id = (SELECT auth.uid()))
    )
  );

DROP POLICY IF EXISTS "members can read membership" ON public.conversation_members;
CREATE POLICY "members can read membership" ON public.conversation_members
  FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.is_conversation_member(conversation_id, (SELECT auth.uid())));

DROP POLICY IF EXISTS "members can read conversations" ON public.conversations;
CREATE POLICY "members can read conversations" ON public.conversations
  FOR SELECT TO authenticated
  USING (public.is_conversation_member(id, (SELECT auth.uid())));

DROP POLICY IF EXISTS "members can read messages" ON public.messages;
CREATE POLICY "members can read messages" ON public.messages
  FOR SELECT TO authenticated
  USING (public.is_conversation_member(conversation_id, (SELECT auth.uid())));

DROP POLICY IF EXISTS "members can send messages as themselves" ON public.messages;
CREATE POLICY "members can send messages as themselves" ON public.messages
  FOR INSERT TO authenticated
  WITH CHECK (
    sender_id = (SELECT auth.uid())
    AND public.is_conversation_member(conversation_id, (SELECT auth.uid()))
  );

DROP POLICY IF EXISTS "senders can edit their own messages" ON public.messages;
CREATE POLICY "senders can edit their own messages" ON public.messages
  FOR UPDATE TO authenticated
  USING (
    sender_id = (SELECT auth.uid())
    AND public.is_conversation_member(conversation_id, (SELECT auth.uid()))
  )
  WITH CHECK (
    sender_id = (SELECT auth.uid())
    AND public.is_conversation_member(conversation_id, (SELECT auth.uid()))
  );

DROP POLICY IF EXISTS "users can read their own profile" ON public.profiles;
CREATE POLICY "users can read their own profile" ON public.profiles
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

DROP POLICY IF EXISTS "users can update their own profile" ON public.profiles;
CREATE POLICY "users can update their own profile" ON public.profiles
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);
