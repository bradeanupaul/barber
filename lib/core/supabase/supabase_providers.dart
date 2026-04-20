import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Global Supabase client (initialized in [main]).
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Auth state stream from Supabase (session + events).
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

/// Current session, or null if signed out.
final sessionProvider = Provider<Session?>((ref) {
  return ref.watch(authStateProvider).maybeWhen(
        data: (authState) => authState.session,
        orElse: () => null,
      );
});

/// Authenticated [User] from GoTrue (JWT / metadata), not `public.users`.
final supabaseAuthUserProvider = Provider<User?>((ref) {
  return ref.watch(sessionProvider)?.user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(sessionProvider) != null;
});
