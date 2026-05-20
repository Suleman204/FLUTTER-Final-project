import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/user_profile.dart';
import '../services/profile_initializer.dart';

class AuthRepository {
  sb.SupabaseClient get _client => SupabaseService.client;

  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      final user = response.user;
      if (user == null) {
        throw Exception("Registration returned no user data.");
      }

      final profile = await ProfileInitializer.initializeProfile(
        user.id,
        fullName: fullName,
      );

      return profile;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception("Invalid credentials or session.");
      }

      return await fetchAndCacheUserProfile(user.id);
    } catch (e) {
      rethrow;
    }
  }

  // --- Sign Out ---
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      await HiveService.clearAll();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'com.fitcache.fitcache://reset-password',
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String newPassword) async {
    try {
      await _client.auth.updateUser(
        sb.UserAttributes(password: newPassword),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<UserProfile> fetchAndCacheUserProfile(String userId) async {
    return await ProfileInitializer.initializeProfile(userId);
  }

  Future<UserProfile> updateProfile(UserProfile updatedProfile) async {
    try {
      final response = await SupabaseService.runWithRetry(() async {
        return await _client
            .from('users_profile')
            .update(updatedProfile.toJson())
            .eq('id', updatedProfile.id)
            .select()
            .single();
      });

      final profile = UserProfile.fromJson(response);
      await HiveService.saveProfile(profile.toJson());
      return profile;
    } catch (_) {
      await HiveService.saveProfile(updatedProfile.toJson());
      await HiveService.queuePendingSync('update_profile', updatedProfile.toJson());
      return updatedProfile;
    }
  }
}
