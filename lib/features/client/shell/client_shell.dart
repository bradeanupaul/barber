import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../map/widgets/map_filters_sheet.dart';

/// Client main chrome: bottom navigation with four tabs (indexed stack).
class ClientShell extends ConsumerWidget {
  const ClientShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _titles = [
    'Book the Look',
    'Discover',
    'Wallet',
    'Profile',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final index = navigationShell.currentIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[index]),
        actions: [
          if (index == 0)
            IconButton(
              tooltip: 'Try it in AR',
              icon: const Icon(Icons.camera_alt_outlined),
              onPressed: () => context.push('/ar-mirror'),
            ),
          if (index == 1)
            IconButton(
              tooltip: 'Filters',
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => showMapFiltersSheet(context, ref),
            ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: _ClientBottomBar(
        currentIndex: index,
        onTap: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        scheme: scheme,
      ),
    );
  }
}

class _ClientBottomBar extends StatelessWidget {
  const _ClientBottomBar({
    required this.currentIndex,
    required this.onTap,
    required this.scheme,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: AppRadius.bottomNavBorderRadius,
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.bottomNavBorderRadius,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: onTap,
                elevation: 0,
                backgroundColor: Colors.transparent,
                selectedItemColor: scheme.primary,
                unselectedItemColor: scheme.onSurfaceVariant,
                type: BottomNavigationBarType.fixed,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dynamic_feed_outlined),
                    activeIcon: Icon(Icons.dynamic_feed_rounded),
                    label: 'Feed',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.explore_outlined),
                    activeIcon: Icon(Icons.explore_rounded),
                    label: 'Map',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.account_balance_wallet_outlined),
                    activeIcon: Icon(Icons.account_balance_wallet_rounded),
                    label: 'Wallet',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
