import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/layout.dart';
import 'providers/map_providers.dart';
import 'widgets/salon_detail_sheet.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final orgsAsync = ref.watch(organizationsMapProvider);
    final visible = ref.watch(visibleOrganizationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppInsets.screenHorizontal.copyWith(top: 4, bottom: 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search salons by name',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(mapSearchQueryProvider.notifier).state = '';
                        setState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (v) {
              ref.read(mapSearchQueryProvider.notifier).state = v;
              setState(() {});
            },
          ),
        ),
        Expanded(
          child: orgsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Could not load map data',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () => ref.invalidate(organizationsMapProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            data: (_) {
              final center = visible.isNotEmpty
                  ? LatLng(visible.first.lat, visible.first.lng)
                  : const LatLng(44.4268, 26.1025);

              return ClipRRect(
                borderRadius: AppRadius.cardBorderRadius,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: center,
                        initialZoom: visible.length == 1 ? 14 : 11,
                        minZoom: 3,
                        maxZoom: 18,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.barber',
                        ),
                        MarkerLayer(
                          markers: [
                            for (final org in visible)
                              Marker(
                                width: 52,
                                height: 52,
                                point: LatLng(org.lat, org.lng),
                                child: _SalonMarkerPin(
                                  active: org.isActive,
                                  scheme: scheme,
                                  onTap: () =>
                                      showSalonDetailSheet(context, org: org),
                                ),
                              ),
                          ],
                        ),
                      ],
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
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SalonMarkerPin extends StatelessWidget {
  const _SalonMarkerPin({
    required this.active,
    required this.scheme,
    required this.onTap,
  });

  final bool active;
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
              radius: 22,
              backgroundColor: active ? scheme.primary : scheme.outline,
              child: Icon(
                Icons.content_cut_rounded,
                color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
                size: 22,
              ),
            ),
          ),
          Container(
            width: 3,
            height: 10,
            decoration: BoxDecoration(
              color: active ? scheme.primary : scheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
