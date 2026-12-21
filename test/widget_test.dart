import 'package:flutter_test/flutter_test.dart';
import 'package:private_messenger/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('rejects missing backend configuration', () {
      const config = AppConfig(supabaseUrl: '', supabaseAnonKey: '');
      expect(config.hasBackendConfig, isFalse);
    });
    test('requires HTTPS and a public key', () {
      const insecure = AppConfig(supabaseUrl: 'http://example.supabase.co', supabaseAnonKey: 'public-key');
      const missingKey = AppConfig(supabaseUrl: 'https://example.supabase.co', supabaseAnonKey: '');
      expect(insecure.hasBackendConfig, isFalse);
      expect(missingKey.hasBackendConfig, isFalse);
    });
    test('accepts HTTPS and a configured public key', () {
      const config = AppConfig(supabaseUrl: 'https://example.supabase.co', supabaseAnonKey: 'public-key');
      expect(config.hasBackendConfig, isTrue);
    });
  });
}
