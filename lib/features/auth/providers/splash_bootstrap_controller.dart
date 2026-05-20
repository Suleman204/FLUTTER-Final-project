import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/bootstrap/app_initializer.dart';
import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/user_profile.dart';
import '../services/profile_initializer.dart';
import '../../expenses/repositories/expense_repository.dart';
import '../../fitness/repositories/fitness_repository.dart';
import 'auth_provider.dart';

enum SplashBootstrapStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  failed,
}

class SplashBootstrapNotifier extends StateNotifier<SplashBootstrapStatus> {
  final Ref _ref;

  SplashBootstrapNotifier(this._ref)
      : super(SplashBootstrapStatus.initial);

  Future<void> runBootstrap() async {
    if (state == SplashBootstrapStatus.loading) return;
    state = SplashBootstrapStatus.loading;

    debugPrint("[BOOTSTRAP] runBootstrap started");
    final stopwatch = Stopwatch()..start();

    try {
      if (!AppInitializer.hasInitialized) {
        final initRes = await AppInitializer.initialize();
        if (!initRes.isSuccess) {
          debugPrint("[BOOTSTRAP] AppInitializer failed: ${initRes.errorMessage}");
          state = SplashBootstrapStatus.failed;
          return;
        }
      }

      debugPrint("[BOOTSTRAP] Supabase initialized");

      final user = SupabaseService.currentUser;

      if (user == null) {
        debugPrint("[BOOTSTRAP] Session restored: none found");

        stopwatch.stop();
        final elapsed = stopwatch.elapsedMilliseconds;

        if (elapsed < 1500) {
          await Future.delayed(
            Duration(milliseconds: 1500 - elapsed),
          );
        }

        _ref
            .read(authControllerProvider.notifier)
            .setUnauthenticated();

        state = SplashBootstrapStatus.unauthenticated;
        return;
      }

      debugPrint("[BOOTSTRAP] Session restored: User ID ${user.id}");

      UserProfile? cachedProfile;

      try {
        final cachedJson = HiveService.getProfile();

        if (cachedJson != null) {
          cachedProfile = UserProfile.fromJson(cachedJson);
          debugPrint("[BOOTSTRAP] Local cache loaded: ${cachedProfile.fullName}");
        } else {
          debugPrint("[BOOTSTRAP] Local cache loaded: empty");
        }
      } catch (e) {
        debugPrint("[BOOTSTRAP] Error reading local cache: $e");
      }

      if (cachedProfile == null) {
        cachedProfile = UserProfile(
          id: user.id,
          fullName:
              user.userMetadata?['full_name'] as String? ?? 'FitCache User',
          avatarUrl:
              'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
          dailyWaterTargetMl: 3000,
          weeklyWorkoutTargetDays: 5,
          createdAt: DateTime.now(),
        );
      }

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      if (elapsed < 1500) {
        await Future.delayed(
          Duration(milliseconds: 1500 - elapsed),
        );
      }

      _ref
          .read(authControllerProvider.notifier)
          .setAuthenticatedProfile(cachedProfile);

      state = SplashBootstrapStatus.authenticated;

      _runBackgroundSync(
        user.id,
        user.userMetadata?['full_name'] as String?,
      );
    } catch (e, stack) {
      debugPrint("[BOOTSTRAP] Critical Failure: $e\n$stack");

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      if (elapsed < 1500) {
        await Future.delayed(
          Duration(milliseconds: 1500 - elapsed),
        );
      }

      _ref
          .read(authControllerProvider.notifier)
          .setUnauthenticated();

      state = SplashBootstrapStatus.failed;
    }
  }

  void _runBackgroundSync(String userId, String? fullName) {
    Future(() async {
      debugPrint("[BOOTSTRAP] Background sync started");

      try {
        final remoteProfile = await ProfileInitializer.initializeProfile(
          userId,
          fullName: fullName,
        ).timeout(
          const Duration(seconds: 4),
        );

        _ref
            .read(authControllerProvider.notifier)
            .updateProfileStateSilently(remoteProfile);
      } catch (e) {
        debugPrint("[BOOTSTRAP] Background profile sync failed: $e");
      }

      try {
        final coreTables = [
          'users_profile',
          'expenses',
          'workouts',
          'water_logs'
        ];

        for (final table in coreTables) {
          SupabaseService.warmTableCache(table).catchError((e) {
            debugPrint("[BOOTSTRAP] Cache warm failed for $table: $e");
            return false;
          });
        }
      } catch (e) {
        debugPrint("[BOOTSTRAP] Cache warming error: $e");
      }

      try {
        final expenseRepo = ExpenseRepository();
        await expenseRepo.syncOfflinePendingChanges();

        final fitnessRepo = FitnessRepository();
        await fitnessRepo.syncOfflinePendingChanges();
      } catch (e) {
        debugPrint("[BOOTSTRAP] Offline sync failed: $e");
      }
    });
  }
}

final splashBootstrapProvider =
    StateNotifierProvider<SplashBootstrapNotifier, SplashBootstrapStatus>(
  (ref) => SplashBootstrapNotifier(ref),
);