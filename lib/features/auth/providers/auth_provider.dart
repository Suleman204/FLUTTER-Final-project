import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../repositories/auth_repository.dart';
import '../models/user_profile.dart';
import '../../../services/database/supabase_service.dart';

part 'auth_provider.g.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserProfile? userProfile;
  final String? errorMessage;

  AuthState({
    required this.status,
    this.userProfile,
    this.errorMessage,
  });

  factory AuthState.initial() =>
      AuthState(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? userProfile,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      userProfile: userProfile ?? this.userProfile,
      errorMessage: errorMessage,
    );
  }
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  late final AuthRepository _repository;

  @override
  AuthState build() {
    _repository = AuthRepository();
    return AuthState.initial();
  }

  void setAuthenticatedProfile(UserProfile profile) {
    state = AuthState(
      status: AuthStatus.authenticated,
      userProfile: profile,
    );
  }

  void updateProfileStateSilently(UserProfile profile) {
    if (state.status == AuthStatus.authenticated) {
      state = state.copyWith(userProfile: profile);
    }
  }

  void setUnauthenticated() {
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final profile =
          await _repository.signIn(email: email, password: password);

      state = AuthState(
        status: AuthStatus.authenticated,
        userProfile: profile,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  Future<void> signUp(
    String email,
    String password,
    String fullName,
  ) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final profile = await _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      state = AuthState(
        status: AuthStatus.authenticated,
        userProfile: profile,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await _repository.signOut();
      state = AuthState(status: AuthStatus.unauthenticated);
    } catch (_) {
      state = AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> updateProfile(UserProfile updatedProfile) async {
    state = state.copyWith(userProfile: updatedProfile);

    try {
      final updated =
          await _repository.updateProfile(updatedProfile);

      state = state.copyWith(userProfile: updated);
    } catch (_) {
      // offline fallback already handled
    }
  }

  Future<String?> uploadAvatar(
    List<int> fileBytes,
    String extension,
  ) async {
    final profile = state.userProfile;
    if (profile == null) return null;

    final userId = profile.id;
    final path = '$userId.$extension';

    try {
      final storage = SupabaseService.client.storage;

      await storage.from('avatars').uploadBinary(
            path,
            Uint8List.fromList(fileBytes),
            fileOptions: const sb.FileOptions(upsert: true),
          );

      final url =
          storage.from('avatars').getPublicUrl(path);

      final updated = profile.copyWith(avatarUrl: url);
      await updateProfile(updated);

      return url;
    } catch (_) {
      return null;
    }
  }
}