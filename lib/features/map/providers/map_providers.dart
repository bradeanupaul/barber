import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../models/organization_map_row.dart';

/// Text query for salon name search (case-insensitive substring).
final mapSearchQueryProvider = StateProvider<String>((ref) => '');

class MapFilters {
  const MapFilters({
    this.maxPrice = 500.0,
    this.minRating = 0.0,
    this.openOnly = false,
  });

  final double maxPrice;
  final double minRating;
  final bool openOnly;

  MapFilters copyWith({
    double? maxPrice,
    double? minRating,
    bool? openOnly,
  }) {
    return MapFilters(
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      openOnly: openOnly ?? this.openOnly,
    );
  }
}

final mapFiltersProvider = StateProvider<MapFilters>((ref) => const MapFilters());

final organizationsMapProvider =
    FutureProvider.autoDispose<List<OrganizationMapRow>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final response = await client.from('organizations').select('''
        id,
        name,
        address,
        lat,
        lng,
        is_active,
        barbers ( rating ),
        services ( default_price )
      ''');

  final list = response as List<dynamic>;
  return list
      .map((e) => Map<String, dynamic>.from(e as Map))
      .where((m) => m['lat'] != null && m['lng'] != null)
      .map(OrganizationMapRow.fromSupabase)
      .toList();
});

final visibleOrganizationsProvider = Provider<List<OrganizationMapRow>>((ref) {
  final async = ref.watch(organizationsMapProvider);
  final query = ref.watch(mapSearchQueryProvider).trim().toLowerCase();
  final filters = ref.watch(mapFiltersProvider);

  return async.maybeWhen(
    data: (orgs) {
      var list = orgs;
      if (query.isNotEmpty) {
        list = list
            .where(
              (o) => o.name.toLowerCase().contains(query),
            )
            .toList();
      }
      if (filters.openOnly) {
        list = list.where((o) => o.isActive).toList();
      }
      list = list.where((o) {
        if (filters.minRating > 0) {
          final r = o.avgBarberRating ?? 0;
          if (r < filters.minRating) return false;
        }
        if (o.minServicePrice != null && o.minServicePrice! > filters.maxPrice) {
          return false;
        }
        return true;
      }).toList();
      return list;
    },
    orElse: () => [],
  );
});
