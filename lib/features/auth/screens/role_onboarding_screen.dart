import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../../models/enums/user_role.dart';
import '../providers/auth_repository_provider.dart';

class RoleOnboardingScreen extends HookConsumerWidget {
  const RoleOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = useState<UserRole?>(null);
    final isLoading = useState(false);
    final scheme = Theme.of(context).colorScheme;

    Future<void> continueTapped() async {
      final role = selected.value;
      if (role == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Choose how you want to use the app.'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        );
        return;
      }
      isLoading.value = true;
      try {
        await ref.read(authRepositoryProvider).completeRoleOnboarding(role);
        if (!context.mounted) return;
        switch (role) {
          case UserRole.client:
            context.go('/client/feed');
          case UserRole.barber:
            context.go('/barber');
          case UserRole.salonAdmin:
            context.go('/salon');
        }
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        );
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppInsets.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                'How will you use Barber?',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pick a role to tailor your home screen. You can refine details later.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: ListView(
                  children: [
                    _RoleCard(
                      title: 'Client',
                      subtitle: 'Book looks, explore the feed, and manage your wallet.',
                      icon: Icons.auto_awesome_outlined,
                      selected: selected.value == UserRole.client,
                      onTap: () => selected.value = UserRole.client,
                    ),
                    const SizedBox(height: 16),
                    _RoleCard(
                      title: 'Barber',
                      subtitle: 'Showcase work, manage bookings, and rent chairs.',
                      icon: Icons.content_cut_rounded,
                      selected: selected.value == UserRole.barber,
                      onTap: () => selected.value = UserRole.barber,
                    ),
                    const SizedBox(height: 16),
                    _RoleCard(
                      title: 'Salon owner',
                      subtitle: 'Run your organization, staff, and chair rentals.',
                      icon: Icons.storefront_outlined,
                      selected: selected.value == UserRole.salonAdmin,
                      onTap: () => selected.value = UserRole.salonAdmin,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: isLoading.value ? null : continueTapped,
                child: isLoading.value
                    ? SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.onPrimary,
                        ),
                      )
                    : const Text('Continue'),
              ),
              TextButton(
                onPressed: isLoading.value
                    ? null
                    : () async {
                        await ref.read(authRepositoryProvider).signOut();
                      },
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(
          color: selected ? scheme.primary : scheme.outline.withOpacity(0.35),
          width: selected ? 2 : 1,
        ),
        color: selected
            ? scheme.primaryContainer.withOpacity(0.55)
            : scheme.surfaceContainerHighest,
        boxShadow: selected
            ? [
                BoxShadow(
                  color: scheme.primary.withOpacity(0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.cardBorderRadius,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    color: scheme.primary.withOpacity(0.12),
                  ),
                  child: Icon(icon, color: scheme.primary, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          key: const ValueKey('sel'),
                          color: scheme.primary,
                          size: 28,
                        )
                      : const SizedBox(
                          key: ValueKey('empty'),
                          width: 28,
                          height: 28,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
