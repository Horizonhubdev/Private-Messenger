class AppConfig {
  const AppConfig({required this.supabaseUrl, required this.supabaseAnonKey});
  final String supabaseUrl;
  final String supabaseAnonKey;

  factory AppConfig.fromEnvironment() => AppConfig(
        supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
        supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
      );

  bool get hasBackendConfig => supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;
}
