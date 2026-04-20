import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../auth/providers/auth_repository_provider.dart';
import '../../../core/supabase/supabase_providers.dart';

class ClientProfileScreen extends ConsumerWidget {
  const ClientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseAuthUserProvider);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: AppInsets.screen.copyWith(top: 8, bottom: 32),
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        CircleAvatar(
          radius: 44,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            (user?.email ?? '?')[0].toUpperCase(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user?.email ?? 'Signed in',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: () => context.push('/virtual-consult'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Virtual consult (reverse bidding)'),
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: () async {
            await ref.read(authRepositoryProvider).signOut();
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}
