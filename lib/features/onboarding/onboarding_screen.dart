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
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  bool _loginMode = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!widget.config.hasBackendConfig) {
      setState(() => _error = 'Backend is not configured. Follow README.md setup steps.');
      return;
    }
    final password = _passwordController.text;
    if (password.length < 12) {
      setState(() => _error = 'Use a password with at least 12 characters.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await Backend.initialize(widget.config);
      if (_loginMode) {
        await Backend.signInWithMessengerId(messengerId: _idController.text, password: password);
      } else {
        final messengerId = await Backend.registerAccount(password);
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Save your Messenger ID'),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('This ID is how people find you and how you sign in. Save it somewhere safe.'),
              const SizedBox(height: 14),
              SelectableText(messengerId, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            ]),
            actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('I saved it'))],
          ),
        );
      }
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) setState(() => _error = error.toString().replaceFirst('Bad state: ', '').replaceFirst('FormatException: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: Center(child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 64, height: 64, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.forum_rounded, color: Colors.white, size: 34)),
              const SizedBox(height: 28),
              Text(_loginMode ? 'Welcome back.' : 'Your conversations.\nYour privacy.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.08)),
              const SizedBox(height: 14),
              Text('Use a unique Messenger ID and password. No phone number or personal email is required.', style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 24),
              if (_loginMode) ...[
                TextField(controller: _idController, textCapitalization: TextCapitalization.characters, autocorrect: false, decoration: const InputDecoration(labelText: 'Messenger ID', hintText: 'PM-0123456789ABCDEF0123', border: OutlineInputBorder())),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(labelText: 'Password (12+ characters)', border: const OutlineInputBorder(), suffixIcon: IconButton(onPressed: () => setState(() => _obscurePassword = !_obscurePassword), icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: _busy ? null : _submit, child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(_busy ? 'Please wait…' : _loginMode ? 'Sign in with Messenger ID' : 'Create my Messenger ID')))),
              const SizedBox(height: 12),
              Center(child: TextButton(onPressed: _busy ? null : () => setState(() { _loginMode = !_loginMode; _error = null; }), child: Text(_loginMode ? 'New here? Create an ID' : 'Already have an ID? Sign in'))),
              if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))],
              const SizedBox(height: 20),
              const Text('Save your Messenger ID and remember your password. Cross-device account recovery is not implemented yet. Messages are not end-to-end encrypted in this early build.', style: TextStyle(color: Colors.black54, fontSize: 12)),
            ],
          )),
        ))),
      );
}
