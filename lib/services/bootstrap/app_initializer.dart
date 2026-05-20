import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/supabase_service.dart';
import '../cache/hive_service.dart';

class AppInitializer {
  AppInitializer._();

  static bool _hasInitialized = false;
  static bool get hasInitialized => _hasInitialized;


  static Future<InitializationResult> initialize() async {
    if (_hasInitialized) {
      return InitializationResult.success();
    }

    try {
      
      try {
        await dotenv.load(fileName: ".env");
        debugPrint("Initializer: .env loaded successfully.");
      } catch (e) {
        debugPrint("Initializer Warning (dotenv): $e. Using static fallback configuration.");
      }

      
      try {
        await HiveService.initialize();
        debugPrint("Initializer: Hive initialized successfully.");
      } catch (e) {
        debugPrint("Initializer Error (Hive): $e");
        return InitializationResult.failure("Local caching database failed to initialize: $e");
      }

      
      try {
        
        final url = dotenv.env['SUPABASE_URL'];
        final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

        
        await SupabaseService.initialize(
          customUrl: url,
          customAnonKey: anonKey,
        );
        debugPrint("Initializer: Supabase connected successfully.");
      } catch (e) {
        debugPrint("Initializer Error (Supabase): $e");
        return InitializationResult.failure("Database network connection failed: $e");
      }

    
      try {
        await SharedPreferences.getInstance();
        debugPrint("Initializer: SharedPreferences warmed up.");
      } catch (e) {
        debugPrint("Initializer Warning (SharedPreferences): $e");
      }

      _hasInitialized = true;
      return InitializationResult.success();
    } catch (e) {
      debugPrint("Initializer Critical Failure: $e");
      return InitializationResult.failure("Unexpected critical error: $e");
    }
  }
}

class InitializationResult {
  final bool isSuccess;
  final String? errorMessage;

  InitializationResult._({required this.isSuccess, this.errorMessage});

  factory InitializationResult.success() => InitializationResult._(isSuccess: true);
  factory InitializationResult.failure(String message) => InitializationResult._(isSuccess: false, errorMessage: message);
}
