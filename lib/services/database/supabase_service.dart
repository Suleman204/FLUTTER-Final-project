import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._(); 

  static const String url = 'https://sdvriqxnddhunrpdrlma.supabase.co';
  static const String anonKey = 'sb_publishable_9r9h-36fKKjZ2F35kwkX8A__j9hnmlY';


  static Future<void> initialize({String? customUrl, String? customAnonKey}) async {
    await Supabase.initialize(
      url: customUrl ?? url,
      anonKey: customAnonKey ?? anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  
  static User? get currentUser => client.auth.currentUser;
  static Session? get currentSession => client.auth.currentSession;
  static bool get isAuthenticated => currentUser != null;


  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  static Future<bool> warmTableCache(String tableName) async {
    try {
      await runWithRetry(() async {
        await client.from(tableName).select('id').limit(1);
      });
      return true;
    } on PostgrestException catch (e) {
      if (e.message.contains("Could not find the table") ||
          e.message.contains("does not exist") ||
          e.code == '42P01') {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }


  static Future<T> runWithRetry<T>(
    Future<T> Function() queryBlock, {
    int maxRetries = 2,
    List<int> delaysMs = const [500, 1200],
  }) async {
    int attempts = 0;
    while (true) {
      try {
        return await queryBlock();
      } catch (e) {
        attempts++;
        if (attempts > maxRetries) {
          rethrow;
        }
        final delay = delaysMs[attempts - 1];
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }
}
