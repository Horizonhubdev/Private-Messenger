import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:private_messenger/config/app_config.dart';

class Backend {
  Backend._();
  static bool _initialized = false;
  static bool get isInitialized => _initialized;
  static bool get hasSession => _initialized && client.auth.currentSession != null;
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize(AppConfig config) async {
    if (_initialized) return;
    if (!config.hasBackendConfig) throw StateError('Supabase URL and public key are required.');
    await Supabase.initialize(url: config.supabaseUrl, anonKey: config.supabaseAnonKey);
    _initialized = true;
  }

  static String _internalAlias(String messengerId) =>
      '${messengerId.trim().toLowerCase()}@accounts.private-messenger.invalid';

  /// Creates an account whose visible credentials are Messenger ID + password.
  /// The internal Auth email alias is never shown and is not a contact address.
  static Future<String> registerAccount(String password) async {
    final response = await client.functions.invoke('register', body: {'password': password});
    if (response.status < 200 || response.status >= 300 || response.data is! Map) {
      final data = response.data;
      final message = data is Map ? data['error'] : null;
      throw StateError(message is String ? message : 'Account creation failed.');
    }
    final messengerId = (response.data as Map)['messenger_id'];
    if (messengerId is! String || !RegExp(r'^PM-[A-F0-9]{10}$').hasMatch(messengerId)) {
      throw StateError('The account service returned an invalid Messenger ID.');
    }
    try {
      await client.auth.signInWithPassword(email: _internalAlias(messengerId), password: password);
    } catch (_) {
      throw StateError('Account created. Save this Messenger ID: $messengerId. Sign-in failed; try signing in with this ID and password.');
    }
    return messengerId;
  }

  static Future<void> signInWithMessengerId({required String messengerId, required String password}) async {
    final normalized = messengerId.trim().toUpperCase();
    if (!RegExp(r'^PM-[A-F0-9]{10}$').hasMatch(normalized)) {
      throw const FormatException('Enter a valid Messenger ID, such as PM-0123456789.');
    }
    await client.auth.signInWithPassword(email: _internalAlias(normalized), password: password);
  }

  static String? get currentUserId => _initialized ? client.auth.currentUser?.id : null;
}
