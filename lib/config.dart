/// Supabase sozlamalari. Qiymatlar kodga yozilmaydi,
/// `--dart-define` orqali beriladi (GitHub Actions secrets).
///
/// flutter build apk --release \
///   --dart-define=SUPABASE_URL=... \
///   --dart-define=SUPABASE_ANON_KEY=...
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}
