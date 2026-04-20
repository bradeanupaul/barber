import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/layout.dart';
import '../providers/barber_dashboard_providers.dart';
import 'chair_booking_sheet.dart';

class BarberChairMapTab extends ConsumerStatefulWidget {
  const BarberChairMapTab({super.key});

  @override
  ConsumerState<BarberChairMapTab> createState() => _BarberChairMapTabState();
}

class _BarberChairMapTabState extends ConsumerState<BarberChairMapTab> {
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rowsAsync = ref.watch(chairListingsMapProvider);

    return rowsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: AppInsets.screen,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Could not load chairs',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(chairListingsMapProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (rows) {
        if (rows.isEmpty) {
          return Center(
            child: Padding(
              padding: AppInsets.screen,
              child: Text(
                'No chairs listed yet. Salon admins can post rentals under B2B.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          );
        }

        final center = LatLng(rows.first.lat, rows.first.lng);

        return ClipRRect(
          borderRadius: AppRadius.cardBorderRadius,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: rows.length == 1 ? 13.5 : 11,
                  minZoom: 3,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.barber',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final row in rows)
                        Marker(
                          width: 56,
                          height: 56,
                          point: LatLng(row.lat, row.lng),
                          child: _ChairPin(
                            scheme: scheme,
                            onTap: () => showChairBookingSheet(
                              context,
                              ref,
                              row: row,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  color: scheme.surface.withOpacity(0.95),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Text(
                      'Tap a pin to rent a chair (hourly or daily).',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surface.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      '© OpenStreetMap',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 10,
                          ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChairPin extends StatelessWidget {
  const _ChairPin({
    required this.scheme,
    required this.onTap,
  });

  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            elevation: 6,
            shadowColor: Colors.black45,
            shape: const CircleBorder(),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: scheme.tertiary,
              child: Icon(
                Icons.chair_rounded,
                color: scheme.onTertiary,
                size: 26,
              ),
            ),
          ),
          Container(
            width: 3,
            height: 10,
            decoration: BoxDecoration(
              color: scheme.tertiary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
