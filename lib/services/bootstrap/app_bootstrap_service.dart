import 'dart:async';
import 'package:flutter/foundation.dart';
import '../database/supabase_service.dart';
import '../cache/hive_service.dart';
import '../../../features/auth/services/profile_initializer.dart';
import '../../../features/auth/models/user_profile.dart';
import '../../../features/expenses/repositories/expense_repository.dart';
import '../../../features/fitness/repositories/fitness_repository.dart';

class AppBootstrapService {
  AppBootstrapService._();

  static Future<UserProfile?> bootstrap() async {
    // 1. Initialize local cache and Hive database box adapters
    try {
      await HiveService.initialize();
    } catch (e) {
      debugPrint("Bootstrap Error (Hive Init): $e");
    }

    UserProfile? cachedProfile;
    final cachedJson = HiveService.getProfile();
    if (cachedJson != null) {
      try {
        cachedProfile = UserProfile.fromJson(cachedJson);
      } catch (_) {
      }
    }

    try {
      await SupabaseService.initialize();
    } catch (e) {
      debugPrint("Bootstrap Error (Supabase Init): $e. Operating in safe offline fallback mode.");
      return cachedProfile; // Return cached data immediately if offline
    }

    try {
      final user = SupabaseService.currentUser;
      if (user != null) {
        _warmDatabaseCaches();

        final profile = await ProfileInitializer.initializeProfile(
          user.id,
          fullName: user.userMetadata?['full_name'] as String?,
        );

        _triggerBackgroundSyncs();

        return profile;
      }
    } catch (e) {
      debugPrint("Bootstrap Error (Session restoration / Sync): $e");
      return cachedProfile;
    }

    return null; 
  }

  static void _warmDatabaseCaches() {
    final coreTables = ['users_profile', 'expenses', 'workouts', 'water_logs'];
    for (final table in coreTables) {
      SupabaseService.warmTableCache(table).catchError((e) {
        debugPrint("Silent Table Cache Warming Failed for '$table': $e");
        return false;
      });
    }
  }

  static void _triggerBackgroundSyncs() async {
    try {
      final expenseRepo = ExpenseRepository();
      await expenseRepo.syncOfflinePendingChanges();

      final fitnessRepo = FitnessRepository();
      await fitnessRepo.syncOfflinePendingChanges();
    } catch (e) {
      debugPrint("Silent Background Data Synchronization halted: $e");
    }
  }
}
