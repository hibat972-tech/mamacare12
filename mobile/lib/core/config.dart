// Settings passed at build time with --dart-define (nothing secret is stored in the code).
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY'); // publishable key only
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://127.0.0.1:8000');

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
