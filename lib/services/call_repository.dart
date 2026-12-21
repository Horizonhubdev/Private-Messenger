import 'package:private_messenger/services/backend.dart';

class CallRepository {
  CallRepository._();

  static Future<String> startCall({required String conversationId, required bool video}) async {
    final result = await Backend.client.rpc('create_call', params: {'p_conversation_id': conversationId, 'p_media_kind': video ? 'video' : 'audio'});
    if (result is! String || result.isEmpty) throw StateError('Could not start call.');
    return result;
  }

  static Future<void> acceptCall(String callId) async {
    final result = await Backend.client.rpc('accept_call', params: {'p_call_id': callId});
    if (result != true) throw StateError('This call is no longer available.');
  }

  static Future<void> endCall(String callId) async { await Backend.client.rpc('end_call', params: {'p_call_id': callId}); }

  static Future<void> sendSignal({required String callId, required String kind, Map<String, dynamic> payload = const {}}) async {
    final senderId = Backend.currentUserId;
    if (senderId == null) throw StateError('Sign in before calling.');
    await Backend.client.from('call_signals').insert({'call_id': callId, 'sender_id': senderId, 'signal_kind': kind, 'payload': payload});
  }

  static Future<List<Map<String, dynamic>>> getIceServers() async {
    final response = await Backend.client.functions.invoke('turn-credentials');
    if (response.status < 200 || response.status >= 300 || response.data is! Map) {
      throw StateError('TURN relay is not configured.');
    }
    final rows = (response.data as Map)['ice_servers'];
    if (rows is! List || rows.isEmpty) throw StateError('No ICE servers were returned.');
    return rows.cast<Map<String, dynamic>>();
  }

  static Stream<List<Map<String, dynamic>>> watchSignals(String callId) => Backend.client.from('call_signals').stream(primaryKey: ['id']).eq('call_id', callId).order('created_at').map((rows) => rows.cast<Map<String, dynamic>>());

  static Stream<List<Map<String, dynamic>>> watchIncomingCalls(String userId) => Backend.client.from('call_sessions').stream(primaryKey: ['id']).eq('callee_id', userId).eq('status', 'ringing').order('created_at').map((rows) => rows.cast<Map<String, dynamic>>());
}
