import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/layout.dart';
import '../providers/barber_dashboard_providers.dart';

class BarberScheduleTab extends ConsumerWidget {
  const BarberScheduleTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barberAsync = ref.watch(currentBarberProvider);
    final bookingsAsync = ref.watch(barberTodayBookingsProvider);

    return barberAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (barber) {
        if (barber == null) {
          return Center(
            child: Padding(
              padding: AppInsets.screen,
              child: Text(
                'No barber profile is linked to this account yet.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          );
        }

        return bookingsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString())),
          data: (rows) {
            final dayFmt = DateFormat('EEEE, MMM d');
            final timeFmt = DateFormat.jm();
            final today = DateTime.now();

            return ListView(
              padding: AppInsets.screen.copyWith(top: 8, bottom: 120),
              children: [
                Text(
                  dayFmt.format(today),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Today’s schedule',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 20),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'No appointments yet today.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                else
                  ...rows.map((row) {
                    final start =
                        DateTime.parse(row['start_time'] as String).toLocal();
                    final end =
                        DateTime.parse(row['end_time'] as String).toLocal();
                    final status = row['status'] as String? ?? '';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          '${timeFmt.format(start)} – ${timeFmt.format(end)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(status.replaceAll('_', ' ')),
                        trailing: const Icon(Icons.event_rounded),
                      ),
                    );
                  }),
              ],
            );
          },
        );
      },
    );
  }
}
