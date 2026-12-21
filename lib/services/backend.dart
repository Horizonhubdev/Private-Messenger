import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:private_messenger/config/app_config.dart';

class Backend {
  Backend._();
  static bool _initialized = false;
  static bool get isInitialized => _initialized;
  static SupabaseClient get client => Supabase.instance.client;
  static bool get hasSession => _initialized && client.auth.currentSession != null;

  static Future<void> initialize(AppConfig config) async {
    if (_initialized) return;
    if (!config.hasBackendConfig) throw StateError('Supabase URL and public key are required.');
    await Supabase.initialize(url: config.supabaseUrl, anonKey: config.supabaseAnonKey);
    _initialized = true;
  }

  /// Phone-free first-run prototype. Anonymous identities are not portable to a new device.
  static Future<String> createGuestIdentity() async {
    final response = await client.auth.signInAnonymously();
    final user = response.user;
    if (user == null) throw StateError('Could not create an identity.');
    final profile = await client.from('profiles').select('messenger_id').eq('user_id', user.id).maybeSingle();
    if (profile != null && profile['messenger_id'] is String) return profile['messenger_id'] as String;
    final created = await client.from('profiles').insert({'user_id': user.id}).select('messenger_id').single();
    return created['messenger_id'] as String;
  }

  static String? get currentUserId => _initialized ? client.auth.currentUser?.id : null;
}
