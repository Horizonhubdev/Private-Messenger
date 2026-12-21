class AppConfig {
  const AppConfig({required this.supabaseUrl, required this.supabaseAnonKey});
  final String supabaseUrl;
  final String supabaseAnonKey;

  // This is a public client configuration, not a secret. Allow build-time overrides
  // for local/staging projects while making the configured project work out of the box.
  factory AppConfig.fromEnvironment() => AppConfig(
        supabaseUrl: const String.fromEnvironment(
          'SUPABASE_URL',
          defaultValue: 'https://cqprjthqgwjaayapaebk.supabase.co',
        ),
        supabaseAnonKey: const String.fromEnvironment(
          'SUPABASE_ANON_KEY',
          defaultValue: 'sb_publishable_5miog1FL6MwMccJtBJHbrw_7fqXSYMe',
        ),
      );

  bool get hasBackendConfig => supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;
}
