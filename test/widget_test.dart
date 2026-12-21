import 'package:flutter_test/flutter_test.dart';
import 'package:private_messenger/config/app_config.dart';
import 'package:private_messenger/domain/messenger_id.dart';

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

  group('MessengerId', () {
    test('accepts new 80-bit IDs and normalizes lowercase input', () {
      expect(MessengerId.isValid('PM-0123456789ABCDEF0123'), isTrue);
      expect(MessengerId.normalize(' pm-0123456789abcdef0123 '), 'PM-0123456789ABCDEF0123');
    });
    test('accepts legacy IDs for compatibility', () {
      expect(MessengerId.isValid('PM-0123ABCDEF'), isTrue);
    });
    test('rejects malformed IDs', () {
      expect(MessengerId.isValid('PM-123'), isFalse);
      expect(() => MessengerId.normalize('PM-123'), throwsFormatException);
    });
  });
}
