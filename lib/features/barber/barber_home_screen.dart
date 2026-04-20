import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/constants/layout.dart';
import 'widgets/barber_chair_map_tab.dart';
import 'widgets/barber_schedule_tab.dart';
import 'widgets/flash_drop_sheet.dart';

class BarberHomeScreen extends ConsumerStatefulWidget {
  const BarberHomeScreen({super.key});

  @override
  ConsumerState<BarberHomeScreen> createState() => _BarberHomeScreenState();
}

class _BarberHomeScreenState extends ConsumerState<BarberHomeScreen> {
  int _index = 0;

  static const _titles = ['Calendar', 'Rent a chair'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
      ),
      body: Padding(
        padding: _index == 1
            ? AppInsets.screenHorizontal.copyWith(top: 8, bottom: 8)
            : EdgeInsets.zero,
        child: IndexedStack(
          index: _index,
          children: const [
            BarberScheduleTab(),
            BarberChairMapTab(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Chairs map',
          ),
        ],
      ),
      floatingActionButton: _index == 0
          ? _FlashDropFab(
              onPressed: () => showFlashDropSheet(context, ref),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

/// Wide, prominent CTA for Flash Drop.
class _FlashDropFab extends StatelessWidget {
  const _FlashDropFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final fabWidth = width > 520 ? 420.0 : width * 0.88;

    return Material(
      elevation: 10,
      shadowColor: scheme.primary.withOpacity(0.45),
      borderRadius: BorderRadius.circular(20),
      color: scheme.primary,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: fabWidth,
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 34,
                color: scheme.onPrimary,
              ),
              const SizedBox(width: 12),
              Text(
                'Flash Drop',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
