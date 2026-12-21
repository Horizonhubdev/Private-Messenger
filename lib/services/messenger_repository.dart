import 'package:private_messenger/services/backend.dart';

class MessengerRepository {
  MessengerRepository._();

  static Future<List<Map<String, dynamic>>> getConversations() async {
    final result = await Backend.client.rpc('get_my_conversations');
    return (result as List).cast<Map<String, dynamic>>();
  }

  static Future<Map<String, dynamic>?> findProfile(String messengerId) async {
    final result = await Backend.client.rpc(
      'find_profile_by_messenger_id',
      params: {'p_messenger_id': messengerId.trim().toUpperCase()},
    );
    final rows = (result as List).cast<Map<String, dynamic>>();
    return rows.isEmpty ? null : rows.first;
  }

  static Future<String> createDirectConversation(String messengerId) async {
    final result = await Backend.client.rpc(
      'create_direct_conversation',
      params: {'p_target_messenger_id': messengerId.trim().toUpperCase()},
    );
    if (result is! String || result.isEmpty) {
      throw StateError('The conversation could not be created.');
    }
    return result;
  }

  static Stream<List<Map<String, dynamic>>> watchMessages(String conversationId) {
    return Backend.client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at')
        .map((rows) => rows.cast<Map<String, dynamic>>());
  }

  static Future<void> sendMessage({
    required String conversationId,
    required String body,
  }) async {
    final normalized = body.trim();
    if (normalized.isEmpty) return;
    if (normalized.length > 10000) throw ArgumentError('Message is too long.');
    final senderId = Backend.currentUserId;
    if (senderId == null) throw StateError('You are not signed in on this device.');
    await Backend.client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': senderId,
      'body': normalized,
    });
  }
}
