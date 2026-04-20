import 'package:flutter/material.dart';

import '../../core/constants/layout.dart';
import 'widgets/ai_supply_manager_card.dart';
import 'widgets/chair_listings_panel.dart';

class SalonOwnerHomeScreen extends StatefulWidget {
  const SalonOwnerHomeScreen({super.key});

  @override
  State<SalonOwnerHomeScreen> createState() => _SalonOwnerHomeScreenState();
}

class _SalonOwnerHomeScreenState extends State<SalonOwnerHomeScreen> {
  int _index = 0;

  static const _titles = ['Dashboard', 'B2B'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          _SalonDashboardTab(),
          ChairListingsPanel(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.business_center_outlined),
            selectedIcon: Icon(Icons.business_center_rounded),
            label: 'B2B',
          ),
        ],
      ),
    );
  }
}

class _SalonDashboardTab extends StatelessWidget {
  const _SalonDashboardTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppInsets.screen.copyWith(top: 12, bottom: 32),
      children: [
        Text(
          'Salon overview',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Operational tools for your location.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 24),
        const AiSupplyManagerCard(),
      ],
    );
  }
}
