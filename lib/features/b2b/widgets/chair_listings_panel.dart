import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../models/chair_listing.dart';
import '../../barber/providers/barber_dashboard_providers.dart';
import '../providers/salon_dashboard_providers.dart';

class ChairListingsPanel extends ConsumerStatefulWidget {
  const ChairListingsPanel({super.key});

  @override
  ConsumerState<ChairListingsPanel> createState() => _ChairListingsPanelState();
}

class _ChairListingsPanelState extends ConsumerState<ChairListingsPanel> {
  final _titleController = TextEditingController(text: 'Station 3');
  final _hourlyController = TextEditingController(text: '25');
  final _dailyController = TextEditingController(text: '180');
  bool _busy = false;

  @override
  void dispose() {
    _titleController.dispose();
    _hourlyController.dispose();
    _dailyController.dispose();
    super.dispose();
  }

  Future<void> _addListing(String orgId) async {
    final hourly = double.tryParse(_hourlyController.text.trim());
    final daily = double.tryParse(_dailyController.text.trim());
    if (hourly == null || daily == null || hourly < 0 || daily < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enter valid hourly and daily rates.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final client = ref.read(supabaseClientProvider);
      await client.from('chair_listings').insert(<String, dynamic>{
        'org_id': orgId,
        'title': _titleController.text.trim().isEmpty
            ? 'Chair'
            : _titleController.text.trim(),
        'hourly_rate': hourly,
        'daily_rate': daily,
        'is_active': true,
      });
      ref.invalidate(chairListingsForOrgProvider(orgId));
      ref.invalidate(chairListingsMapProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Chair listing published.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleActive(ChairListing listing, String orgId) async {
    final client = ref.read(supabaseClientProvider);
    await client.from('chair_listings').update(<String, dynamic>{
      'is_active': !listing.isActive,
    }).eq('id', listing.id);
    ref.invalidate(chairListingsForOrgProvider(orgId));
    ref.invalidate(chairListingsMapProvider);
  }

  @override
  Widget build(BuildContext context) {
    final orgAsync = ref.watch(salonPrimaryOrgProvider);

    return orgAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (org) {
        if (org == null) {
          return Center(
            child: Padding(
              padding: AppInsets.screen,
              child: Text(
                'Create an organization first to list chair rentals.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          );
        }

        final listingsAsync = ref.watch(chairListingsForOrgProvider(org.id));

        return ListView(
          padding: AppInsets.screen.copyWith(bottom: 32),
          children: [
            Text(
              'WeWork for Salons',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Post an open chair at hourly and daily rates. Independent barbers book from the Chairs map.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Label (e.g. Station 3)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hourlyController,
                    decoration: const InputDecoration(
                      labelText: 'Hourly (USD)',
                      prefixText: '\$ ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _dailyController,
                    decoration: const InputDecoration(
                      labelText: 'Daily (USD)',
                      prefixText: '\$ ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : () => _addListing(org.id),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: _busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('List chair for rent'),
            ),
            const SizedBox(height: 28),
            Text(
              'Your listings',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            listingsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text(e.toString()),
              data: (listings) {
                if (listings.isEmpty) {
                  return Text(
                    'No chairs listed yet.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  );
                }
                return Column(
                  children: [
                    for (final c in listings)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(c.title),
                          subtitle: Text(
                            '\$${c.hourlyRate.toStringAsFixed(2)}/hr · '
                            '\$${c.dailyRate.toStringAsFixed(2)}/day',
                          ),
                          trailing: Switch(
                            value: c.isActive,
                            onChanged: (_) => _toggleActive(c, org.id),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}
