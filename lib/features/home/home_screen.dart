import 'package:flutter/material.dart';
import 'package:private_messenger/services/backend.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Private Messenger', style: TextStyle(fontWeight: FontWeight.w800)), actions: [
          IconButton(tooltip: 'About', onPressed: () => showAboutDialog(context: context, applicationName: 'Private Messenger', applicationVersion: '0.1.0', children: const [Text('A work-in-progress private messenger foundation.')]), icon: const Icon(Icons.settings_outlined)),
        ]),
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.lock_outline_rounded, size: 56), const SizedBox(height: 16),
          Text('Welcome', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 8),
          const Text('Your account foundation is active. Chats, contacts, end-to-end encryption, and calls are the next milestones.', textAlign: TextAlign.center),
          if (Backend.currentUserId != null) ...[const SizedBox(height: 20), Text('Device identity: ${Backend.currentUserId!.substring(0, 8)}…', style: Theme.of(context).textTheme.labelSmall)],
        ]))),
      );
}
