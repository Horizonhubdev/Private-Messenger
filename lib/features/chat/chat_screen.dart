import 'package:flutter/material.dart';
import 'package:private_messenger/features/calls/call_screen.dart';
import 'package:private_messenger/services/backend.dart';
import 'package:private_messenger/services/call_repository.dart';
import 'package:private_messenger/services/messenger_repository.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversationId, required this.title, required this.messengerId});
  final String conversationId;
  final String title;
  final String messengerId;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  bool _sending = false;
  bool _startingCall = false;

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _send() async {
    if (_sending || _controller.text.trim().isEmpty) return;
    final body = _controller.text;
    setState(() => _sending = true);
    try {
      await MessengerRepository.sendMessage(conversationId: widget.conversationId, body: body);
      _controller.clear();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message could not be sent. Check your connection and access policies.')));
    } finally { if (mounted) setState(() => _sending = false); }
  }

  Future<void> _startCall(bool video) async {
    if (_startingCall) return;
    setState(() => _startingCall = true);
    try {
      final callId = await CallRepository.startCall(conversationId: widget.conversationId, video: video);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CallScreen(
        callId: callId,
        conversationId: widget.conversationId,
        peerName: widget.title,
        video: video,
        incoming: false,
      )));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not start call. Apply call migrations and check microphone/camera permissions.')));
    } finally { if (mounted) setState(() => _startingCall = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(widget.messengerId, style: Theme.of(context).textTheme.labelSmall),
        ]), actions: [
          IconButton(onPressed: _startingCall ? null : () => _startCall(false), icon: const Icon(Icons.call_outlined), tooltip: 'Voice call'),
          IconButton(onPressed: _startingCall ? null : () => _startCall(true), icon: const Icon(Icons.videocam_outlined), tooltip: 'Video call'),
        ]),
        body: Column(children: [
          Expanded(child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: MessengerRepository.watchMessages(widget.conversationId),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text('Could not load messages. Check Realtime and database setup.'));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final messages = snapshot.data!;
              if (messages.isEmpty) return const Center(child: Text('Say hello to start the conversation.'));
              return ListView.builder(padding: const EdgeInsets.all(16), itemCount: messages.length, itemBuilder: (context, index) {
                final message = messages[index];
                final mine = message['sender_id'] == Backend.currentUserId;
                return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(
                  constraints: const BoxConstraints(maxWidth: 320),
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: mine ? Theme.of(context).colorScheme.primary : Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: Text(message['body'] as String? ?? '', style: TextStyle(color: mine ? Colors.white : Colors.black87)),
                ));
              });
            },
          )),
          SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: Row(children: [
            Expanded(child: TextField(controller: _controller, minLines: 1, maxLines: 5, maxLength: 10000, decoration: const InputDecoration(hintText: 'Message', border: OutlineInputBorder(), counterText: ''), onSubmitted: (_) => _send())),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: _sending ? null : _send, icon: const Icon(Icons.send_rounded), tooltip: 'Send message'),
          ]))),
        ]),
      );
}
