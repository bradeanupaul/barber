import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/enums/user_role.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUpWithPassword({
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  /// Persists role in `public.users` and marks onboarding complete in JWT metadata.
  Future<void> completeRoleOnboarding(UserRole role) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Not signed in');
    }

    await _client.from('users').update(<String, dynamic>{
      'role': _roleToColumn(role),
    }).eq('id', user.id);

    await _client.auth.updateUser(
      UserAttributes(
        data: <String, dynamic>{
          'onboarding_complete': true,
          'app_role': _roleToColumn(role),
        },
      ),
    );
  }

  static String _roleToColumn(UserRole role) {
    switch (role) {
      case UserRole.client:
        return 'client';
      case UserRole.barber:
        return 'barber';
      case UserRole.salonAdmin:
        return 'salon_admin';
    }
  }
}
