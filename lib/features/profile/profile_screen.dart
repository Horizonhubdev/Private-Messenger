import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:private_messenger/config/app_config.dart';
import 'package:private_messenger/features/onboarding/onboarding_screen.dart';
import 'package:private_messenger/services/backend.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  String? _messengerId;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _nameController.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      final userId = Backend.currentUserId;
      if (userId == null) throw StateError('No active session');
      final row = await Backend.client.from('profiles').select('messenger_id, display_name').eq('user_id', userId).single();
      if (!mounted) return;
      setState(() { _messengerId = row['messenger_id'] as String?; _nameController.text = row['display_name'] as String? ?? ''; });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load your profile. Check the database migrations.');
    } finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || name.length > 48) { setState(() => _error = 'Display name must be between 1 and 48 characters.'); return; }
    final userId = Backend.currentUserId;
    if (userId == null) return;
    setState(() { _saving = true; _error = null; });
    try {
      await Backend.client.from('profiles').update({'display_name': name, 'updated_at': DateTime.now().toUtc().toIso8601String()}).eq('user_id', userId);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved.')));
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save your profile.');
    } finally { if (mounted) setState(() => _saving = false); }
  }

  Future<void> _signOut() async {
    try { await Backend.client.auth.signOut(); } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => OnboardingScreen(config: AppConfig.fromEnvironment())), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your profile'), actions: [IconButton(onPressed: _signOut, icon: const Icon(Icons.logout_rounded), tooltip: 'Sign out')]),
    body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(24), children: [
      const CircleAvatar(radius: 38, child: Icon(Icons.person_outline_rounded, size: 42)),
      const SizedBox(height: 24),
      Text('Messenger ID', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [Expanded(child: SelectableText(_messengerId ?? 'Unavailable', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))), IconButton(onPressed: _messengerId == null ? null : () async { await Clipboard.setData(ClipboardData(text: _messengerId!)); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Messenger ID copied.'))); }, icon: const Icon(Icons.copy_rounded), tooltip: 'Copy ID')]))),
      const SizedBox(height: 20),
      TextField(controller: _nameController, maxLength: 48, decoration: const InputDecoration(labelText: 'Display name', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save profile')),
      if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))],
      const SizedBox(height: 24),
      const Text('Keep your Messenger ID and password safe. Account recovery and device management are not implemented yet.', style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}
