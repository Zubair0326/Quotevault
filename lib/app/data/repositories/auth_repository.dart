import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _supabase = Supabase.instance.client;

  Future<UserModel?> signUp(String email, String password, String name) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Create user profile
        await _supabase.from('user_profiles').insert({
          'id': response.user!.id,
          'name': name,
        });

        return UserModel(
          id: response.user!.id,
          email: email,
          name: name,
        );
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final profileData = await _supabase
            .from('user_profiles')
            .select()
            .eq('id', response.user!.id)
            .single();

        return UserModel(
          id: response.user!.id,
          email: email,
          name: profileData['name'],
          avatarUrl: profileData['avatar_url'],
        );
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  Stream<AuthState> authStateChanges() {
    return _supabase.auth.onAuthStateChange;
  }

  Future<UserModel?> getUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final profileData = await _supabase
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .single();

      return UserModel(
        id: user.id,
        email: user.email!,
        name: profileData['name'],
        avatarUrl: profileData['avatar_url'],
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile(String name, String? avatarUrl) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    await _supabase.from('user_profiles').update({
      'name': name,
      'avatar_url': avatarUrl,
    }).eq('id', user.id);
  }
}