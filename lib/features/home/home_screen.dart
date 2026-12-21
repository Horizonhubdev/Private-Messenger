import 'dart:async';
import 'package:flutter/material.dart';
import 'package:private_messenger/features/calls/call_screen.dart';
import 'package:private_messenger/services/backend.dart';
import 'package:private_messenger/services/call_repository.dart';
import 'package:private_messenger/services/messenger_repository.dart';
import 'package:private_messenger/features/chat/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _conversations = [];
  final Set<String> _promptedCallIds = {};
  StreamSubscription<List<Map<String, dynamic>>>? _incomingSubscription;
  bool _loading = true;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _refresh();
    final userId = Backend.currentUserId;
    if (userId != null) {
      _incomingSubscription = CallRepository.watchIncomingCalls(userId).listen((rows) {
        for (final row in rows) {
          final id = row['id'] as String?;
          if (id != null && !_promptedCallIds.contains(id) && row['status'] == 'ringing') {
            _promptedCallIds.add(id);
            unawaited(_promptIncomingCall(row));
          }
        }
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _incomingSubscription?.cancel();
    super.dispose();
  }

  Future<void> _promptIncomingCall(Map<String, dynamic> call) async {
    if (!mounted) return;
    final video = call['media_kind'] == 'video';
    final answer = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(video ? 'Incoming video call' : 'Incoming voice call'),
        content: const Text('Someone is calling you in Private Messenger.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Decline')),
          FilledButton.icon(onPressed: () => Navigator.of(context).pop(true), icon: const Icon(Icons.call), label: const Text('Answer')),
        ],
      ),
    );
    if (!mounted) return;
    if (answer == true) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CallScreen(
        callId: call['id'] as String,
        conversationId: call['conversation_id'] as String,
        peerName: 'Incoming call',
        video: video,
        incoming: true,
      )));
    } else {
      try { await CallRepository.endCall(call['id'] as String); } catch (_) {}
    }
  }

  Future<void> _refresh() async {
    if (mounted) setState(() => _loading = true);
    try {
      final rows = await MessengerRepository.getConversations();
      if (mounted) setState(() => _conversations = rows);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load chats. Apply all Supabase migrations first.')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _startChat() async {
    final controller = TextEditingController();
    final messengerId = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Start a private chat'),
      content: TextField(controller: controller, autofocus: true, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Messenger ID', hintText: 'PM-0123456789'), onSubmitted: (value) => Navigator.of(context).pop(value.trim())),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.of(context).pop(controller.text.trim()), child: const Text('Continue'))],
    ));
    controller.dispose();
    if (!mounted || messengerId == null || messengerId.isEmpty) return;
    setState(() => _opening = true);
    try {
      final profile = await MessengerRepository.findProfile(messengerId);
      if (profile == null) throw StateError('No user found');
      final conversationId = await MessengerRepository.createDirectConversation(messengerId);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ChatScreen(
        conversationId: conversationId,
        title: profile['display_name'] as String? ?? 'New user',
        messengerId: profile['messenger_id'] as String? ?? messengerId.toUpperCase(),
      )));
      await _refresh();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not start chat. Check the ID and make sure both accounts exist.')));
    } finally { if (mounted) setState(() => _opening = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Private Messenger', style: TextStyle(fontWeight: FontWeight.w800)), actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh_rounded), tooltip: 'Refresh chats'),
          IconButton(onPressed: () => showAboutDialog(context: context, applicationName: 'Private Messenger', applicationVersion: '0.1.0', children: const [Text('A work-in-progress private messenger. Messages are not end-to-end encrypted yet.')]), icon: const Icon(Icons.info_outline_rounded), tooltip: 'About'),
        ]),
        floatingActionButton: FloatingActionButton.extended(onPressed: _opening ? null : _startChat, icon: const Icon(Icons.add_comment_outlined), label: Text(_opening ? 'Opening…' : 'New chat')),
        body: _loading ? const Center(child: CircularProgressIndicator()) : _conversations.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.forum_outlined, size: 56), const SizedBox(height: 16),
                Text('No conversations yet', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8), const Text('Tap “New chat” and enter someone’s Messenger ID.'),
              ])))
            : RefreshIndicator(onRefresh: _refresh, child: ListView.separated(
                itemCount: _conversations.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 76),
                itemBuilder: (context, index) {
                  final row = _conversations[index];
                  final name = row['peer_display_name'] as String? ?? 'New user';
                  final id = row['peer_messenger_id'] as String? ?? '';
                  return ListTile(
                    leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?')),
                    title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text((row['last_message'] as String?)?.isNotEmpty == true ? row['last_message'] as String : id, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ChatScreen(conversationId: row['conversation_id'] as String, title: name, messengerId: id))),
                  );
                },
              )),
      );
}
