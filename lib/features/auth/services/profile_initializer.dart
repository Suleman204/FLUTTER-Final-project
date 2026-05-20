import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/user_profile.dart';

class ProfileInitializer {
  ProfileInitializer._();

  static Future<UserProfile> initializeProfile(String userId, {String? fullName}) async {
    // 1. Safe Check: Load cached local profile first for instant load
    final cached = HiveService.getProfile();
    UserProfile? localProfile;
    if (cached != null) {
      try {
        localProfile = UserProfile.fromJson(cached);
      } catch (_) {
      }
    }

    final tableExists = await SupabaseService.warmTableCache('users_profile');
    if (!tableExists) {
      // Table doesn't exist yet / cache not warmed. Safe fallback to local cache or local default.
      if (localProfile != null) return localProfile;
      final localDefault = _createLocalDefault(userId, fullName);
      await HiveService.saveProfile(localDefault.toJson());
      return localDefault;
    }

    UserProfile? remoteProfile;
    try {
      final response = await SupabaseService.runWithRetry(() async {
        return await SupabaseService.client
            .from('users_profile')
            .select()
            .eq('id', userId)
            .maybeSingle();
      });

      if (response != null) {
        remoteProfile = UserProfile.fromJson(response);
      }
    } catch (_) {
      if (localProfile != null) return localProfile;
    }

    if (remoteProfile == null) {
      final defaultProfile = localProfile ?? _createLocalDefault(userId, fullName);
      try {
        final inserted = await SupabaseService.runWithRetry(() async {
          // Prevent duplicates by checking if the row was created in parallel (e.g., by db triggers)
          final check = await SupabaseService.client
              .from('users_profile')
              .select('id')
              .eq('id', userId)
              .maybeSingle();
          
          if (check != null) {
            final existing = await SupabaseService.client
                .from('users_profile')
                .select()
                .eq('id', userId)
                .single();
            return existing;
          }

          return await SupabaseService.client
              .from('users_profile')
              .insert(defaultProfile.toJson())
              .select()
              .single();
        });
        
        remoteProfile = UserProfile.fromJson(inserted);
      } catch (_) {
        remoteProfile = defaultProfile;
      }
    }

    await HiveService.saveProfile(remoteProfile.toJson());
    return remoteProfile;
  }

  static UserProfile _createLocalDefault(String userId, String? fullName) {
    return UserProfile(
      id: userId,
      fullName: fullName ?? 'FitCache User',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
      dailyWaterTargetMl: 3000,
      weeklyWorkoutTargetDays: 5,
      createdAt: DateTime.now(),
    );
  }
}
