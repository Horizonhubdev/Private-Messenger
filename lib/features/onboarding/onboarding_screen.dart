import 'package:flutter/material.dart';
import 'package:private_messenger/config/app_config.dart';
import 'package:private_messenger/services/backend.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.config});
  final AppConfig config;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _createIdentity() async {
    if (!widget.config.hasBackendConfig) {
      setState(() => _error = 'Backend is not configured. Follow README.md setup steps.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await Backend.initialize(widget.config);
      final messengerId = await Backend.createGuestIdentity();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Your Messenger ID'),
          content: SelectableText(messengerId),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Continue'))],
        ),
      );
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not create your ID. Check backend setup and database policies.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: 64, height: 64,
                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(22)),
                    child: const Icon(Icons.forum_rounded, color: Colors.white, size: 34)),
                  const SizedBox(height: 28),
                  Text('Your conversations.\nYour privacy.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.08)),
                  const SizedBox(height: 14),
                  Text('Create a Messenger ID without sharing your phone number. This early build is a foundation; secure cross-device recovery and end-to-end encryption are still in development.', style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 28),
                  SizedBox(width: double.infinity, child: FilledButton(onPressed: _busy ? null : _createIdentity, child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(_busy ? 'Creating ID…' : 'Create my ID')))),
                  if (_error != null) ...[const SizedBox(height: 16), Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))],
                  const SizedBox(height: 22),
                  const Text('No phone number or email is requested. This prototype does not yet support recovering your identity on a new device.', style: TextStyle(color: Colors.black54, fontSize: 12)),
                ]),
              ),
            ),
          ),
        ),
      );
}
