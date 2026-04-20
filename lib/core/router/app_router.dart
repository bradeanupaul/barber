import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/role_onboarding_screen.dart';
import '../../features/auth/utils/onboarding.dart';
import '../../features/barber/barber_home_screen.dart';
import '../../features/b2b/salon_owner_home_screen.dart';
import '../../features/booking/booking_wizard_screen.dart';
import '../../features/booking/models/booking_entry.dart';
import '../../features/virtual_consult/virtual_consult_screen.dart';
import '../../features/client/profile/client_profile_screen.dart';
import '../../features/client/shell/client_shell.dart';
import '../../features/feed/ar_mirror_screen.dart';
import '../../features/feed/feed_screen.dart';
import '../../features/map/map_screen.dart';
import '../../features/wallet/wallet_screen.dart';
import 'go_router_refresh.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = GoRouterRefresh(ref);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: _authRedirect,
    routes: [
      GoRoute(
        path: '/ar-mirror',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ArMirrorScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/booking',
        pageBuilder: (context, state) {
          final entry = bookingEntryFromExtra(state.extra);
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: entry == null
                ? Scaffold(
                    appBar: AppBar(title: const Text('Booking')),
                    body: const Center(
                      child: Text('Missing booking context.'),
                    ),
                  )
                : BookingWizardScreen(entry: entry),
            transitionsBuilder: (context, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          );
        },
      ),
      GoRoute(
        path: '/virtual-consult',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const VirtualConsultScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/onboarding/role',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const RoleOnboardingScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/barber',
        builder: (context, state) => const BarberHomeScreen(),
      ),
      GoRoute(
        path: '/salon',
        builder: (context, state) => const SalonOwnerHomeScreen(),
      ),
      GoRoute(
        path: '/client',
        redirect: (context, state) {
          if (state.uri.path == '/client') {
            return '/client/feed';
          }
          return null;
        },
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) {
              return ClientShell(navigationShell: navigationShell);
            },
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'feed',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: const FeedScreen(),
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'map',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: const MapScreen(),
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'wallet',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: const WalletScreen(),
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'profile',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: const ClientProfileScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

String? _authRedirect(BuildContext context, GoRouterState state) {
  final session = Supabase.instance.client.auth.currentSession;
  final user = Supabase.instance.client.auth.currentUser;
  final path = state.uri.path;
  final onboarding = isOnboardingComplete(user?.userMetadata);
  final appRole = user?.userMetadata?['app_role'] as String?;

  String homeForRole() {
    switch (appRole) {
      case 'barber':
        return '/barber';
      case 'salon_admin':
        return '/salon';
      case 'client':
      default:
        return '/client/feed';
    }
  }

  if (session == null) {
    if (path == '/login') return null;
    return '/login';
  }

  if (!onboarding) {
    if (path == '/onboarding/role') return null;
    return '/onboarding/role';
  }

  final home = homeForRole();

  if (path == '/login' || path == '/onboarding/role') {
    return home;
  }

  if (path == '/' || path.isEmpty) {
    return home;
  }

  if (path == '/client') {
    return '/client/feed';
  }

  if (appRole == 'barber') {
    if (path.startsWith('/client') || path.startsWith('/salon')) {
      return '/barber';
    }
  } else if (appRole == 'salon_admin') {
    if (path.startsWith('/client') || path.startsWith('/barber')) {
      return '/salon';
    }
  } else {
    if (path.startsWith('/barber') || path.startsWith('/salon')) {
      return '/client/feed';
    }
  }

  return null;
}
