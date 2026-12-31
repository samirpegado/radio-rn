import 'environment.dart';

class AppConfig {
  static const supabaseUrl = Environment.supabaseUrl;
  static const supabaseAnonKey = Environment.supabaseAnonKey;

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
